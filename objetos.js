

// 2. Comprobar y recorrer propiedades con forEach
let tieneNombre = false;
let tieneApellido = false;

Object.keys(persona).forEach((clave) => {
  if (clave === "nombre") tieneNombre = true;
  if (clave === "apellido") tieneApellido = true;
  console.log(clave, persona[clave]);
});

console.log("¿Existe nombre?", tieneNombre);
console.log("¿Existe apellido?", tieneApellido);
