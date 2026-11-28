// 1️.-  Crear y modificar objetos
const persona = {
  nombre: "Ana",
  edad: 28,
  trabajo: "Ingeniera"
};
// Validar que el nombre no esté vacío antes de saludar
if (persona.nombre && persona.nombre.trim() !== "") {
  console.log(persona.nombre, persona.edad);
} else {
  console.warn("El campo 'nombre' está vacío y no se puede saludar.");
}

persona.pais = "España";
delete persona.trabajo;

console.log(persona);
console.log(persona["edad"]);

// 2️.- Comprobar y recorrer propiedades con forEach
let tieneNombre = false;
let tieneApellido = false;

Object.keys(persona).forEach(function (clave) {
  if (clave === "nombre") tieneNombre = true;
  if (clave === "apellido") tieneApellido = true;
  console.log(clave, persona[clave]);
});

console.log("¿Existe nombre?", tieneNombre);
console.log("¿Existe apellido?", tieneApellido);

// 3️.- Referencias y clonación superficial
const usuario1 = {
  nombre: "Bakunin",
  edad: 32,
  email: "bakubaku@gmail.com"
};

// referencia (ambas variables apuntan al mismo objeto)
const usuario2 = usuario1;
usuario2.edad = 33;
console.log("Usuario original tras el cambio:", usuario1);

// clon superficial (copia nivel 1)
const usuarioClonado = Object.assign({}, usuario1);
usuarioClonado.email = "bakubaku@alumno.ilerna.com";
console.log("Original:", usuario1);
console.log("Clon:", usuarioClonado);

// 4️.-  Constructor y uso de this
function Car(name, model, year) {
  this.name = name;
  this.model = model;
  this.year = year;
}
const car = new Car("Peugeot", "Rifter", 2020);
console.log(car);

// 5️.-  Symbol como clave no enumerable
const id = Symbol("id");
const empleado = { nombre: "Marta", [id]: 101 };
for (const clave in empleado) {
  console.log(clave, empleado[clave]); // solo muestra la clave enumerable
}
console.log("Id:", empleado[id]);

// 6️.-  Convertir un objeto a texto
const cuentaBancaria = {
  saldo: 1000,
  toString: function () {
    return "Saldo: " + this.saldo + " EUR";
  }
};
console.log(String(cuentaBancaria));

// 7️.-  Herencia de clases
class Vehicle {
  constructor(name) {
    this.name = name;
  }
  move() {
    console.log(this.name + " se está moviendo");
  }
}

class CarExt extends Vehicle {
  constructor(name, model) {
    super(name);
    this.model = model;
  }
  move() {
    console.log(this.name + " está arrancando!");
  }
  info() {
    console.log("El coche " + this.name + " es del modelo " + this.model);
  }
}

const myCar = new CarExt("Toyota", "BZ4X");
myCar.move();
myCar.info();

// 8️.-  Encapsulación con una propiedad privada
class CajaFuerte {
  #codigo;
  constructor(propietario, codigoInicial) {
    this.propietario = propietario;
    this.#codigo = String(codigoInicial);
  }
  verCodigo() {
    return this.#codigo;
  }
  // solo acepta códigos de 4 dígitos
  cambiarCodigo(nuevoCodigo) {
    const codigo = String(nuevoCodigo);
    if (!/^\d{4}$/.test(codigo)) return false;
    this.#codigo = codigo;
    return true;
  }
}

const miCaja = new CajaFuerte("Ana", 1234);
console.log("Código inicial:", miCaja.verCodigo());
console.log("Cambio realizado:", miCaja.cambiarCodigo(5678));
console.log("Código nuevo:", miCaja.verCodigo());

// 9️⃣  Comunicación entre ventana principal e hija mediante postMessage
// Listener en la ventana principal para recibir mensajes de la ventana hija
window.addEventListener('message', function (e) {
  console.log('Mensaje recibido desde la ventana hija:', e.data);
});

// Función para abrir una ventana hija con un botón que envía mensaje al padre
function abrirVentanaHija() {
  const html = `<!DOCTYPE html><html><head><title>Ventana hija</title></head><body>` +
    `<button id="btnEnviar">Enviar mensaje al padre</button>` +
    `<script>` +
    `document.getElementById('btnEnviar').addEventListener('click', function () {` +
    `  window.opener.postMessage('¡Hola desde la ventana hija!', '*');` +
    `});` +
    `</script>` +
    `</body></html>`;
  const child = window.open('', 'ventanaHija', 'width=400,height=200');
  child.document.open();
  child.document.write(html);
  child.document.close();
}

// Abrir la ventana hija (para demo, se ejecuta al cargar este script)
abrirVentanaHija();
