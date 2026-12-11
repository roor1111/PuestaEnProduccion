-- Definición inicial de la tabla de productos.
-- CREATE TABLE IF NOT EXISTS evita errores si la tabla ya existe.
CREATE TABLE IF NOT EXISTS productos (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio NUMERIC(10, 2) NOT NULL
);

-- Datos de demostración insertados al inicializar la base de datos.
INSERT INTO productos (nombre, precio) VALUES
('Portátil', 899.99),
('Teclado Mecánico', 75.50),
('Monitor 27 pulgadas', 240.00);