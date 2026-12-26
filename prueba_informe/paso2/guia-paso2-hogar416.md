# Guía para trabajar tranquilo — Paso 2a, hogar 416

**Sin internet. Solo este documento y el libro `tarea-paso2-hogar416.xlsx`.**
Los dos están en la misma carpeta: `prueba_informe\paso2\`.

Tómate tu tiempo. No hay prisa ni nadie mirando. Si una celda no sale, anota
la duda en la hoja `Notas_Dudas` y sigue con otra cosa; al final me lo cuentas.

---

## 1. Para qué sirve lo que vas a hacer

El paquete calcula la ingesta aparente de un hogar con una cadena de pasos
(gramos → por día → parte comestible → nutrientes → por equivalente de mujer
adulta). Si yo escribiera las pruebas y también este ejercicio, los dos
podríamos repetir el mismo error sin darnos cuenta. Por eso **tú** escribes
las fórmulas, desde los datos crudos, y solo cuando me envíes tus totales
abro yo el sobre sellado con los números del paquete para comparar.

Si coinciden, el camino completo quedó verificado por alguien fuera del paquete: tú.

## 2. Lo que necesitas (nada más)

- Este documento (la guía).
- El libro `tarea-paso2-hogar416.xlsx`, abierto en LibreOffice Calc o Excel.
- Nada de internet, nada de GitHub, nada de otros archivos.

## 3. Antes de empezar (2 minutos)

1. Haz una copia de seguridad por si acaso, en la misma carpeta. En el
   Explorador: clic derecho sobre `tarea-paso2-hogar416.xlsx` → Copiar, y
   luego Pegar. Renombra la copia como `tarea-paso2-hogar416-en-blanco.xlsx`.
   Trabajas sobre el original; la copia se queda intacta.
2. Confirma los colores en la primera hoja que abras:
   - **Amarillo** = dato de entrada. **No lo toques.**
   - **Azul** = celda tuya, en blanco. Ahí escribes tu fórmula.
   - **Verde** = totales. También tuyos, con `SUMA`.
3. Si un número amarillo te parece sospechoso, no lo cambies: escríbelo en
   `Notas_Dudas`. Cambiar un dato en silencio rompería el ejercicio.

## 4. Mapa del libro (5 hojas)

| Hoja | Para qué sirve | ¿Trabajas en ella? |
|---|---|---|
| `Instrucciones` | Resumen corto del trabajo | Léela una vez |
| `AFE` | El equivalente de mujer adulta del hogar | Sí (Parte A) |
| `Calculo_Hogar416` | Los 15 alimentos, uno por fila | Sí (Partes B y C) |
| `Factores` | De dónde sale cada «gramos por unidad» | Solo mirar |
| `Notas_Dudas` | Tus dudas y anotaciones | Sí, cuando surjan |

## 5. Las cinco ideas, en una línea cada una

1. **AFE (equivalente de mujer adulta):** cuántas mujeres adultas de
   referencia «vale» este hogar según sus necesidades de energía. Se calcula
   así: *AFE = suma de requerimientos de todos los miembros ÷ requerimiento
   de la mujer de referencia*. El denominador es la referencia porque el AFE
   es una unidad: dice «este hogar equivale a X mujeres de referencia».
2. **Gramos del periodo:** cantidad × gramos por unidad. Es lo comprado en
   los 7 días, tal cual viene en el diario.
3. **Gramos por día:** gramos del periodo ÷ días. Todo el cálculo posterior
   es diario, como los requerimientos.
4. **Parte comestible por día:** gramos por día × fracción comestible. Lo
   que se tira (cáscara, hueso) no nutre; por eso baja en el plátano (0,65)
   y en el huevo (0,88), y no baja en el arroz (1).
5. **Nutriente del día:** comestible por día × nutriente por 100 g ÷ 100.
   Y al final, **por AFE:** total del hogar ÷ AFE, para expresar la ingesta
   en la misma unidad que los requerimientos.

## 6. Un ejemplo inventado, para ver el dibujo completo

Imagina un alimento que no existe en el hogar 416: 4 paquetes de 250 g,
comprados en 7 días, parte comestible 0,80, con 200 kcal por 100 g.

- Gramos del periodo: 4 × 250 = **1000 g**
- Gramos por día: 1000 ÷ 7 = **142,857 g**
- Comestible por día: 142,857 × 0,80 = **114,286 g**
- Energía del día: 114,286 × 200 ÷ 100 = **228,571 kcal**

Eso es exactamente lo que hacen las columnas M, N, O y P de la matriz.
El hierro (columna Q) sigue el mismo camino con su valor por 100 g.

## 7. Parte A — Hoja `AFE`, paso a paso

Escribe en la columna C (celdas azules) exactamente lo que dice la columna D:

| Celda | Qué calculas | Escribes |
|---|---|---|
| C8 | BMR de la mujer de referencia (pendiente × peso + intercepto) | `=B4*B6+B5` |
| C9 | Requerimiento de la referencia (BMR × PAL) | `=C8*B7` |
| C14 | BMR de la mujer de 49 años | `=B11*B13+B12` |
| C15 | Requerimiento de la mujer de 49 años | `=C14*B7` |
| C17 | Suma del hogar (mujer de 49 + niña; el dato de la niña, 2006, ya está en B16) | `=C15+B16` |
| C18 | **AFE del hogar** = suma ÷ referencia | `=C17/C9` |

**Tu cálculo a mano, ya revisado contigo** (para que compares sin miedo):
mujer de 49 años = 2274,8528 kcal/día; niña = 2006; suma = 4280,8528;
referencia corregida = 2290,7984 (BMR 1301,59, no 1303,59: fue un error de
suma tuyo ya localizado); AFE ≈ 1,86871651. Si tus celdas dan otra cosa,
revisa la fórmula de esa celda antes de sospechar del dato.

## 8. Parte B — Hoja `Calculo_Hogar416`, paso a paso

Cada fila (3 a 17) es un alimento. Las columnas amarillas ya vienen cargadas:
cantidad (D), unidad, gramos por unidad (F), días (G, todos 7), parte
comestible (H), energía por 100 g (I), hierro por 100 g (J), incluido y
validado (K, L: todo «Sí» en este hogar).

### 8.1 Escribe las cinco fórmulas en la primera fila de datos (fila 3)

| Columna | Significado | Escribes en la fila 3 |
|---|---|---|
| M | Gramos en el periodo | `=D3*F3` |
| N | Gramos comprados por día | `=M3/G3` |
| O | Parte comestible por día | `=N3*H3` |
| P | Energía del hogar por día | `=O3*I3/100` |
| Q | Hierro del hogar por día | `=O3*J3/100` |

Fíjate: el único número que tecleas en todo el libro es el **100** de
«por 100 g». Todo lo demás son celdas. Por eso las fórmulas no dependen del
idioma ni de la coma decimal de tu Calc: no llevan comas de argumentos.

### 8.2 Copia la fila hacia abajo, hasta la fila 17

- Método 1: selecciona M3:Q3, copia (Ctrl+C), selecciona M4:Q17 y pega (Ctrl+V).
- Método 2: selecciona M3:Q3 y arrastra la esquinita inferior derecha de la
  selección hacia abajo hasta la fila 17.

Calc ajusta solo los números de fila (en la fila 4, la fórmula de M será
`=D4*F4`, y así sucesivamente). **Son 15 registros: la última fila de datos
es la 17.** Si lees en `Instrucciones` «hasta la fila 15», ignora esa frase:
vale la 17.

### 8.3 Mira la columna R (control)

Ya viene puesta: dice «ok» o «revisar». Debe decir **«ok» en las 15 filas**.
«Revisar» significa que lo comestible supera a lo comprado, lo cual es
imposible: ahí hay una fórmula mal copiada. Corrí­gela antes de seguir.

### 8.4 Ojos: los tres errores que ya viste a mano

1. **El aceite:** en la hoja `Factores`, su factor es **920 g por litro**
   (densidad 0,92 × 1000). Si te sale diez veces mayor, has leído 9,2.
   La densidad viene en la hoja `Factores`; la matriz ya trae el 920 cargado
   en la columna F, así que con `=D*F` no hay nada que inventar.
2. **Dividir entre 7, no entre 78:** los días vienen en la columna G.
   El arroz ya dio ese susto a mano (1406,16 ÷ 7 = 200,88).
3. **Comprado por día (N) antes que comestible (O):** en plátano y huevo,
   la columna N es mayor que la O. Si la O te sale mayor que la N, la
   columna R te avisa con «revisar».

### 8.5 Tus seis primeros alimentos, ya corregidos contigo a mano

Como orientación (son tus propios números revisados, no el sobre sellado):

| Alimento | Gramos periodo | Comprados/día | Comestibles/día |
|---|---|---|---|
| Arroz | 1406,16 | 200,88 | 200,88 |
| Pan | 540 | 77,14285714 | 77,14285714 |
| Plátano | 2240 | 320 | 208 |
| Frijoles rojos | 821,016 | 117,288 | 117,288 |
| Aceite | 441,6 | 63,08571429 | 63,08571429 |
| Huevo | 300 | 42,85714286 | 37,71428571 |

Si tu fila del arroz, por ejemplo, no da 200,88 en la columna N, alguna
fórmula de esa fila está mal escrita. Revisa esa fila; no cambies el dato.

## 9. Parte C — Totales

1. En **M18** escribe: `=SUMA(M3:M17)` (en LibreOffice Calc; en Excel sería
   `=SUM(M3:M17)`). Copia M18 a la derecha hasta Q18. Así quedan los totales
   del hogar para las cinco columnas.
2. En **M20** escribe: `=P18/AFE!C18` → energía por AFE.
3. En **M21** escribe: `=Q18/AFE!C18` → hierro por AFE.

## 10. Si algo falla: síntomas típicos

| Lo que ves | Qué suele ser | Qué hacer |
|---|---|---|
| Columna R dice «revisar» | Comestible mayor que comprado: fórmula de O mal copiada | Revisa la fila; debe ser `=N*H` con los números de su fila |
| `Err:522` en Calc | Referencia circular (una celda se refiere a sí misma) | Mira si escribiste un resultado donde iba una fórmula, o una fórmula en una celda amarilla por error |
| `#DIV/0!` | Dividir entre una celda vacía o cero | Alguna fórmula quedó a medias o copió mal; revisa G y C9 |
| Todo da 0 | Fila copiada desde una fila vacía | Vuelve a copiar desde la fila 3, que es la que tiene las fórmulas escritas por ti |
| Un total «raro» pero R dice «ok» | Puede ser correcto: no todos los alimentos pesan igual | Anota el alimento y la duda en `Notas_Dudas`; lo miramos juntos |

Regla de oro: **ante la duda, anótala; no la tapes cambiando un dato.**

## 11. Al terminar

1. Guarda con Ctrl+S. Cierra el libro y vuelve a abrirlo: los valores deben
   seguir ahí (las fórmulas se recalculan solas).
2. Pásame, por el chat (texto o captura), estos cuatro totales:
   - Energía del hogar por día (P18)
   - Hierro del hogar por día (Q18)
   - Energía por AFE (M20)
   - Hierro por AFE (M21)
3. Añade cualquier duda que hayas anotado en `Notas_Dudas`.
4. **No subas el libro a GitHub y no hagas push.** Se queda en tu disco, en
   esta carpeta. No hace falta internet para entregármelo: basta el chat.

## 12. Qué pasa después

Cuando me lleguen tus totales, abro el sobre sellado y comparamos número a
número, celda a celda. Si coincide todo, el paso 2a queda cerrado y esa hoja
comparada se reutiliza luego en las guías del paso 3. Si algo no coincide,
lo encontramos juntos, con la duda ya anotada diciendo dónde miraste tú.

Sin prisa. Bien hecho vale más que rápido.
