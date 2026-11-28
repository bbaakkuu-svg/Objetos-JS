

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


// 3. Referencias y clonación superficial
const usuario1 = {
  nombre: "Bakunin",
  edad: 32,
  email: "bakubaku@gmail.com",
};

const usuario2 = usuario1; // referencia
usuario2.edad = 33;
console.log("Usuario original tras el cambio:", usuario1);

const usuarioClonado = Object.assign({}, usuario1); // clon superficial
usuarioClonado.email = "bakubaku@alumno.ilerna.com";
console.log("Original:", usuario1);
console.log("Clon:", usuarioClonado);


// 4. Constructor y uso de this
{
  function Car(name, model, year) {
    this.name = name;
    this.model = model;
    this.year = year;
  }

  const car = new Car("Peugeot", "Rifter", 2020);
  console.log(car);
}


// 5. Symbol como clave no enumerable
const id = Symbol("id");
const empleado = { nombre: "Marta", [id]: 101 };

for (const clave in empleado) {
  console.log(clave, empleado[clave]);
}
console.log("Id:", empleado[id]);


// 6. Convertir un objeto a texto
const cuentaBancaria = {
  saldo: 1000,
  toString() {
    return Saldo:  EUR;
  },
};

console.log(String(cuentaBancaria));


// 7. Herencia de clases
{
  class Vehicle {
    constructor(name) {
      this.name = name;
    }
    move() {
      console.log(${this.name} se está moviendo);
    }
  }

  class Car extends Vehicle {
    constructor(name, model) {
      super(name);
      this.model = model;
    }
    move() {
      console.log(${this.name} is Rolling out!);
    }
    info() {
      console.log(this.name, this.model);
    }
  }

  const myCar = new Car("Toyota", "BZ4X");
  myCar.move();
  myCar.info();
}
