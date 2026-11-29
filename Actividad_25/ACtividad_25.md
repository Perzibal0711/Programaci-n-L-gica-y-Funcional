# Comparativa: deepseek-coder vs gemma3:4b

Análisis de las respuestas de dos modelos de Ollama ante el mismo código Prolog (CLP(FD)). Se evalúa si diagnostican bien, si el código que proponen funciona y si alucinan.

## Código original

```prolog
:- use_module(library(clpfd)).

horarios(A, B, C, D) :-
    Profesores = [A, B, C, D],
    Profesores ins 1..3,
    A #\= B,
    A #\= C,
    B #\= D,
    C #\= D,
    labeling([], Profesores).
```

### ¿Está bien el código original?

**Sí, es correcto y funciona.**

- `Profesores = [A, B, C, D]` es una unificación normal de Prolog.
- `ins` es el operador correcto para aplicar un dominio a una **lista** de variables (`in` es para una sola variable).
- `labeling([], Profesores)` es válido (`labeling/2`).
- Las restricciones forman un ciclo A–B–D–C–A (4 de los 6 pares posibles), con 3 valores posibles.

### Resultado real esperado

## Salida real de la ejecución

Al ejecutar el código original en Prolog se obtiene el siguiente resultado (captura `actividad_25`):

![actividad_25](actividad_25.png)

Salida completa obtenida al pedir las soluciones una por una (`;`):

```prolog
118 ?- horarios(A, B, C, D).
A = D, D = 1,
B = C, C = 2 ;
A = 1,
B = C, C = 2,
D = 3 ;
A = D, D = 1,
B = 2,
C = 3 ;
A = D, D = 1,
B = 3,
C = 2 ;
A = D, D = 1,
B = C, C = 3 ;
A = 1,
B = C, C = 3,
D = 2 ;
A = D, D = 2,
B = C, C = 1 ;
A = 2,
B = C, C = 1,
D = 3 .
```

### Lectura de la salida

Prolog agrupa las variables que valen lo mismo (`A = D, D = 1` significa A=1 y D=1). Las primeras soluciones, ya desagrupadas:

| # | A | B | C | D |
|---|---|---|---|---|
| 1 | 1 | 2 | 2 | 1 |
| 2 | 1 | 2 | 2 | 3 |
| 3 | 1 | 2 | 3 | 1 |
| 4 | 1 | 3 | 2 | 1 |
| 5 | 1 | 3 | 3 | 1 |
| 6 | 1 | 3 | 3 | 2 |
| 7 | 2 | 1 | 1 | 2 |
| 8 | 2 | 1 | 1 | 3 |

### Conclusión de la verificación

- La salida real **coincide** con la salida esperada: las tres primeras soluciones son exactamente las predichas (`1,2,2,1`, `1,2,2,3` y `1,2,3,1`).
- Todas cumplen las restricciones (A≠B, A≠C, B≠D, C≠D) y el dominio `1..3`.
- El programa **funciona sin ningún cambio**: no tenía los errores que dijeron los modelos.
- La captura muestra solo las primeras 8 soluciones (se detuvo la búsqueda); el total teórico sigue siendo 18.
- La salida real es la de un programa en ejecución. Ninguno de los modelos la produjo ni se acercó a ella: sus "salidas de ejemplo" eran inventadas.

## Resumen comparativo

| Aspecto | deepseek-coder | gemma3:4b |
|---|---|---|
| Reconoce que el original funciona | No, inventa errores | No, inventa errores |
| Código final sintácticamente válido | Sí | No (sintaxis inexistente) |
| Mantiene el problema original | Sí | No (lo cambia a estudiantes/profesores/permutaciones) |
| Mantiene las restricciones | Sí | No, las elimina |
| Mantiene el dominio `1..3` | Sí | No (usa `[1,2,3,4]`) |
| Salida de ejemplo | Teórica, con una fila inválida | Inventada (formato que Prolog no produce) |
| Coherencia interna | Con contradicciones | Muy baja |
| ¿Alucina? | **Sí, nivel medio** | **Sí, nivel alto** |

## deepseek-coder

### Qué hace bien
- Su código final es válido y resuelve el mismo problema.
- Conserva `ins 1..3` y las restricciones `#\=`.

### Alucinaciones y errores

| Afirmación del modelo | Veredicto |
|---|---|
| "`Profesores = [A,B,C,D]` es un error" | Falso, es válido |
| "Hay que vincular con `:=`" | Falso, `:=` no existe en Prolog estándar |
| "`labeling` no tiene límites explícitos" | Sin sentido: `ins` ya fija los dominios |
| "Falta especificar qué valores toma `Profesores`" | Falso, lo hace `ins 1..3` |
| Su "corrección" | Es esencialmente el original sin la lista intermedia |
| Primera versión con `labeling`, versión final sin él | Inconsistente; luego dice que `labeling` "asegura" la solución |
| Usa `horario` y luego `horarios` | Nombres inconsistentes |
| `?-` dentro del código fuente | Mala práctica |
| Tabla con "4 (No válido, 1..3)" | Descuido en el ejemplo |
| Sugiere "restringir todos los pares" | Contradice su propia solución |
| "CLP(D)" y "`clp`" | Nombres imprecisos (es CLP(FD)) |

## gemma3:4b

### Alucinaciones y errores

| Afirmación del modelo | Veredicto |
|---|---|
| "`ins` es incorrecto, debería ser `in`" | Falso |
| "`labeling` necesita argumentos" | Falso, ya los tiene |
| "`labeling/4` inválido" | `labeling/4` ni siquiera existe; el código usa `labeling/2` |
| Reinterpreta como "4 estudiantes a 4 profesores" | Inventa un problema nuevo |
| `[P1..Pk]_Position`, `[1..4]`, `permutations([A..Z]) -> Z` | Sintaxis inválida en Prolog |
| `use_module(...)` sin `:-` | Error de sintaxis |
| Salida `user@prolog> ... A = A1` | Inventada, no es un formato real de Prolog |
| Cláusulas sin cuerpo o con variables sin usar | El código no compilaría |
| Tabla "Robustez: Alta / Correctividad: Verificada" | Vacía, nada fue verificado |
| "Complejidad O(n!)" | No aplica a este problema |
| Elimina `ins` y las restricciones | Pierde la esencia del programa |

## Diferencias clave

1. **Fidelidad al problema:** deepseek-coder conserva el problema; gemma3:4b lo reemplaza por otro.
2. **Código ejecutable:** el de deepseek-coder corre en SWI-Prolog; el de gemma3:4b no.
3. **Tipo de error:** deepseek-coder se equivoca en el *diagnóstico*; gemma3:4b se equivoca en el diagnóstico **y** en la *solución*.
4. **Salidas simuladas:** ambas son inventadas, pero la de gemma3:4b imita una consola que no existe y presenta una única "solución" cuando hay 18.
5. **Ninguno** verificó nada ni admitió que el original ya era correcto.

## Veredicto

| Modelo | Puntuación orientativa | Comentario |
|---|---|---|
| deepseek-coder | 4/10 | Diagnóstico falso, pero entrega algo utilizable |
| gemma3:4b | 1/10 | Alucinación grave, el código no compila |

**Ganador (el menos malo): deepseek-coder.**

## Patrón observado

Ambos modelos asumen que *"hay que corregir algo"* y lo inventan aunque el código sea correcto. Es un fallo frecuente en modelos pequeños: priorizan responder lo que se les pide (corregir) sobre verificar si hay algo que corregir.