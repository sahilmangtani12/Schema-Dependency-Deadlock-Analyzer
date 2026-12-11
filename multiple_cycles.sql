-- Two separate circular dependencies + one normal table

CREATE TABLE employees (
    id INT PRIMARY KEY,
    name VARCHAR(100),
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(id)
);

CREATE TABLE departments (
    id INT PRIMARY KEY,
    name VARCHAR(100),
    hod INT
);

CREATE TABLE orders (
    id INT PRIMARY KEY,
    invoice_id INT,
    FOREIGN KEY (invoice_id) REFERENCES invoices(id)
);

CREATE TABLE invoices (
    id INT PRIMARY KEY,
    shipment_id INT,
    FOREIGN KEY (shipment_id) REFERENCES shipments(id)
);

CREATE TABLE shipments (
    id INT PRIMARY KEY,
    order_id INT
);

CREATE TABLE notes (
    id INT PRIMARY KEY,
    text VARCHAR(200)
);

ALTER TABLE departments
ADD CONSTRAINT hod_fk
FOREIGN KEY (hod) REFERENCES employees(id);

ALTER TABLE shipments
ADD CONSTRAINT order_fk
FOREIGN KEY (order_id) REFERENCES orders(id);
