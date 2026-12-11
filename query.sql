CREATE TABLE employees(
    id INT PRIMARY KEY AUTO_INCREMENT,
    firstname VARCHAR(255),
    lastname VARCHAR(255),
    age INT,
    email VARCHAR(255),
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(id)
);

CREATE TABLE departments(
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255),
    HOD INT
);

DROP TABLE departments;
DROP TABLE employees;
DROP TABLE department_employee;

ALTER TABLE departments
ADD CONSTRAINT hod_fk
FOREIGN KEY(hod)
REFERENCES employees(id);

CREATE TABLE department_employee(
    department_id INT,
    employee_id INT,
    PRIMARY KEY(department_id,employee_id),
    FOREIGN KEY (department_id) REFERENCES departments(id),
    FOREIGN KEY (employee_id) REFERENCES employees(id)
);

INSERT INTO departments (name) VALUES
('COMPS'),('CHEMICAL'),('IT'),('EXTC'),('AIDS');

INSERT INTO employees (firstname, lastname, age, email, department_id) VALUES
('STUDY','LINK',100,'SL@123.COM',2),
('S','M',19,'SM@GMAIL.COM',5);

DESC employees;

ALTER TABLE departments
DROP CONSTRAINT hod_fk;