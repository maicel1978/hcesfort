#!/usr/bin/env bash
# Preparación aislada de pkgdown para revision-v0.1 en la laptop.
# Inspección: bash aplicar-publicacion-pkgdown-v01.sh --inspect
# Aplicación:  bash aplicar-publicacion-pkgdown-v01.sh --apply
# No hace pull, commit, push, merge, deploy ni limpieza de site/.
set -euo pipefail

mode=${1:---inspect}
repo=${HCESFORT_REPO:-/c/trabajo/repos/hcesfor}
expected_head=${HCESFORT_EXPECTED_HEAD:-e64288dd2392c8706b9804b21b0a9ae042e21c5b}
backup_root=${HCESFORT_BACKUP_ROOT:-/c/trabajo/backups/hcesfort}
site_url='https://maicel1978.github.io/hcesfort'
new_files=(
  '_pkgdown.yml'
  '.github/workflows/pkgdown.yaml'
  'pkgdown/assets/factor-worksheet.csv'
)

fail() {
  printf 'Cancelado: %s\n' "$1" >&2
  exit 1
}

if [ "$mode" != '--inspect' ] && [ "$mode" != '--apply' ]; then
  printf 'Uso: bash %s --inspect\n       bash %s --apply\n' "$0" "$0" >&2
  exit 2
fi
if [ ! -d "$repo" ]; then
  fail "No existe el repositorio: $repo"
fi
repo=$(cd "$repo" && pwd)
git -C "$repo" rev-parse --is-inside-work-tree >/dev/null 2>&1 || \
  fail "La ruta no es un repositorio Git: $repo"

check_repo() {
  local branch head
  branch=$(git -C "$repo" branch --show-current)
  head=$(git -C "$repo" rev-parse HEAD)
  [ "$branch" = 'revision-v0.1' ] || \
    fail "La rama actual es '$branch'; se esperaba 'revision-v0.1'."
  [ "$head" = "$expected_head" ] || \
    fail "HEAD actual es $head; se esperaba $expected_head. No se modificó nada."
}

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/.github/workflows" "$work/pkgdown/assets"

# Copias exactas de los archivos nuevos; las comillas del here-doc evitan
# expansión de ${...} en el workflow.
cat > "$work/_pkgdown.yml" <<'EOF_PKGDOWN'
# Logo: pkgdown/logo.svg is the vector source (teal hexagon, three white
# chevrons). pkgdown/logo.png is its 1200px render; the favicons in
# pkgdown/favicon/ are resized from that render. Regenerate the PNGs from
# the SVG when the logo changes; do not edit the PNGs by hand.
url: https://maicel1978.github.io/hcesfort/
title: hcesfort
destination: site
template:
  bootstrap: 5
navbar:
  structure:
    left: [intro, reference, articles, news]
  # No mailto: navbar component: pkgdown treats every href not starting
  # with http(s) as an internal link and prefixes it with ../ on inner
  # pages, which breaks the address (../mailto:...). The email stays in
  # DESCRIPTION (person) as package metadata.
reference:
- title: Data contracts and validation
  contents:
  - matches("^(validate_|check_|hces_schema)")
- title: Conversions and composition
  contents:
  - matches("^(convert_units|link_composition|unfortified_baseline|fill_composition|unmatched_foods|label_codes|missing_values)")
- title: Intake and fortification
  contents:
  - matches("^(adult_equivalents|apparent_intake|apply_scenario|vehicle_coverage)")
- title: Adequacy and upper levels
  contents:
  - matches("^(inadequacy|above_ul|nutrient_density|who2009_levels)")
- title: Design-based estimation
  contents:
  - matches("^(as_hces_design|estimate_|flag_)")
- title: Food groups
  contents:
  - matches("^food_group")
- title: Readiness and reports
  contents:
  - matches("^(readiness_|linkage_ladder|use_report_template)")
- title: Audit and utilities
  contents:
  - matches("^(audit_|restore_audit|read_|hcesfort_errors)")
- title: Reference data
  contents:
  - matches("^(reference_energy|reference_tables|nutrient_registry|ref_|hces_example)")
EOF_PKGDOWN

cat > "$work/.github/workflows/pkgdown.yaml" <<'EOF_WORKFLOW'
name: pkgdown

on:
  push:
    branches: [main, desarrollo-v0.1]
  pull_request:
  workflow_dispatch:

concurrency:
  group: pkgdown-${{ github.ref }}
  cancel-in-progress: false

jobs:
  pkgdown:
    runs-on: ubuntu-latest
    permissions:
      contents: write
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - uses: actions/checkout@v4

      - uses: r-lib/actions/setup-r@v2
        with:
          use-public-rspm: true

      - uses: r-lib/actions/setup-pandoc@v2

      - uses: quarto-dev/quarto-actions/setup@v2
        with:
          version: release

      - uses: r-lib/actions/setup-r-dependencies@v2
        with:
          extra-packages: any::pkgdown, local::.
          needs: website

      - name: Build site
        run: Rscript -e "pkgdown::build_site_github_pages(new_process = FALSE, install = FALSE, dest_dir = 'site')"

      - name: Deploy to GitHub pages
        if: github.event_name != 'pull_request'
        uses: JamesIves/github-pages-deploy-action@v4
        with:
          branch: gh-pages
          folder: site
EOF_WORKFLOW

cat > "$work/pkgdown/assets/factor-worksheet.csv" <<'EOF_CSV'
unit,food_code,factor,factor_type,density_g_ml,piece_weight_g,source
EOF_CSV

# Modifica DESCRIPTION sin tocar correo, ORCID ni otras líneas locales:
# - conserva la URL si ya existe; si falta, añade la URL pkgdown a la línea
#   URL conocida de la base;
# - añade pkgdown a Suggests solo si no está presente.
cat > "$work/metadata.awk" <<'AWK_METADATA'
{
  lines[NR] = $0
  line = $0
  sub(/\r$/, "", line)

  if (line == "URL: https://github.com/maicel1978/hcesfort") {
    url_line = NR
  }
  if (line ~ /^URL:/ && line ~ /https:\/\/maicel1978.github.io\/hcesfort/) {
    has_site = 1
  }

  if (line == "Suggests:") {
    in_suggests = 1
  } else if (in_suggests && line ~ /^[^ \t]/) {
    in_suggests = 0
  }
  if (in_suggests && line ~ /^    pkgdown,[ \t]*$/) {
    has_pkgdown = 1
  }
  if (in_suggests && line ~ /^    knitr,[ \t]*$/) {
    knitr_line = NR
  }
}
END {
  if (!has_site && !url_line) {
    print "No se reconoció la línea URL esperada de DESCRIPTION." > "/dev/stderr"
    exit 42
  }
  if (!has_pkgdown && !knitr_line) {
    print "No se reconoció el bloque Suggests/knitr de DESCRIPTION." > "/dev/stderr"
    exit 42
  }

  if (!has_site && url_line) {
    raw = lines[url_line]
    ending = ""
    if (raw ~ /\r$/) {
      raw = substr(raw, 1, length(raw) - 1)
      ending = "\r"
    }
    lines[url_line] = raw ", https://maicel1978.github.io/hcesfort" ending
  }

  ending = ""
  if (!has_pkgdown && knitr_line && lines[knitr_line] ~ /\r$/) {
    ending = "\r"
  }
  for (i = 1; i <= NR; i++) {
    print lines[i]
    if (!has_pkgdown && i == knitr_line) {
      print "    pkgdown," ending
    }
  }
}
AWK_METADATA

if ! awk -f "$work/metadata.awk" "$repo/DESCRIPTION" > "$work/DESCRIPTION"; then
  fail "No se pudo preparar DESCRIPTION de forma segura; no se modificó nada."
fi

check_targets() {
  local f
  for f in "${new_files[@]}"; do
    if [ -e "$repo/$f" ] && ! cmp -s "$repo/$f" "$work/$f"; then
      fail "Ya existe $f con contenido diferente; no se sobrescribirá."
    fi
  done
}

check_repo
check_targets
[ -f "$repo/DESCRIPTION" ] || fail "No existe DESCRIPTION en $repo"

backup="$backup_root/$(date -u +%Y%m%dT%H%M%SZ)-pkgdown-v01-$$"
mkdir -p "$backup"
git -C "$repo" status --porcelain=v1 --untracked-files=all > "$backup/status-before.txt"
git -C "$repo" diff --binary HEAD > "$backup/tracked-before.patch"
git -C "$repo" diff --cached --binary > "$backup/staged-before.patch"
cp -- "$repo/DESCRIPTION" "$backup/DESCRIPTION.before"

printf 'Rama: %s\nHEAD: %s\nRepositorio: %s\nBackup: %s\n' \
  "$(git -C "$repo" branch --show-current)" "$(git -C "$repo" rev-parse HEAD)" \
  "$repo" "$backup"
printf '\n--- Estado antes (no se modifica) ---\n'
git -C "$repo" status --short --untracked-files=all

printf '\n--- Cambios propuestos en DESCRIPTION ---\n'
if cmp -s "$repo/DESCRIPTION" "$work/DESCRIPTION"; then
  printf 'DESCRIPTION ya contiene los metadatos; no requiere cambios.\n'
else
  diff -u "$repo/DESCRIPTION" "$work/DESCRIPTION" || true
fi

for f in "${new_files[@]}"; do
  if [ -e "$repo/$f" ]; then
    printf '\n%s ya existe e es idéntico; se conserva sin escribir.\n' "$f"
  else
    printf '\n--- Archivo nuevo: %s ---\n' "$f"
    cat "$work/$f"
  fi
done

if [ "$mode" = '--inspect' ]; then
  printf '\nInspección completada; no se modificó ningún archivo del repositorio.\n'
  exit 0
fi

printf '\n¿Aplicar exactamente estos cambios? Escribe sí: '
read -r confirmation || confirmation=''
if [ "$confirmation" != 'sí' ]; then
  fail "Confirmación no recibida; no se aplicó ningún cambio. Backup: $backup"
fi

# Revalidar antes de escribir para evitar aplicar sobre una ruta cambiada.
check_repo
check_targets
for f in "${new_files[@]}"; do
  if [ ! -e "$repo/$f" ]; then
    mkdir -p "$repo/$(dirname "$f")"
    cp -- "$work/$f" "$repo/$f"
  fi
done
if ! cmp -s "$repo/DESCRIPTION" "$work/DESCRIPTION"; then
  # El archivo ya existe y se creó un backup; se conserva su modo al reescribirlo.
  cat "$work/DESCRIPTION" > "$repo/DESCRIPTION"
fi

printf '\n--- Estado de los archivos afectados ---\n'
git -C "$repo" status --short --untracked-files=all -- \
  DESCRIPTION _pkgdown.yml .github/workflows/pkgdown.yaml \
  pkgdown/assets/factor-worksheet.csv
printf '\n--- git diff --check ---\n'
git -C "$repo" diff --check || true
printf '\nAplicación completada. Backup: %s\n' "$backup"
printf 'No se hizo pull, commit, push, merge, deploy ni limpieza de site/.\n'
