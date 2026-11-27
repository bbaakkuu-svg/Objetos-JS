# 4.6 - Objetos en JavaScript

Ejercicio práctico para trabajar con objetos, sus propiedades y varios
conceptos relacionados de JavaScript. Los ejemplos están organizados por
tarea en [objetos.js](./objetos.js).

## Contenido

1. **Creación y modificación de objetos:** crea `persona`, accede a sus
   propiedades con notación de punto y corchetes, añade `pais` y elimina
   `trabajo`.
2. **Recorrido de propiedades:** usa `Object.keys()` y `forEach()` para
   comprobar si existen `nombre` y `apellido`, e imprimir las claves y los
   valores.
3. **Referencias y clonación:** muestra cómo dos variables pueden referirse al
   mismo objeto y cómo crear una clonación superficial con `Object.assign()`.
4. **Constructor y `this`:** define una función constructora `Car` y crea una
   instancia con `new`.
5. **Claves `Symbol`:** utiliza un símbolo como propiedad de `empleado` y
   comprueba que no aparece en la iteración con `for...in`.
6. **Conversión a texto:** define `toString()` en `cuentaBancaria` para mostrar
   el saldo con un formato legible.
7. **Herencia:** define `Vehicle` y una clase `Car` que hereda de ella,
   sobrescribe `move()` y añade `info()`.
8. **Propiedades privadas:** implementa `CajaFuerte` con el campo privado
   `#codigo`, métodos para consultarlo y cambiarlo, y validación de cuatro
   dígitos.

## Ejecución

Con Node.js instalado, ejecuta desde la carpeta del proyecto:

```sh
node objetos.js
```

El programa imprime ejemplos de cada tarea en la consola. La función
constructora `Car` de la tarea 4 y la clase `Car` de la tarea 7 están dentro de
bloques distintos para poder usar el mismo nombre sin conflicto.
