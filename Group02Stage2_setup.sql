CREATE DATABASE IF NOT EXISTS cmms;
USE cmms;

CREATE TABLE Manager (
  manager_id INT AUTO_INCREMENT PRIMARY KEY,
  mname VARCHAR(100) NOT NULL,
  phone VARCHAR(50),
  email VARCHAR(200)
);

CREATE TABLE Executive_officer (
  officer_id INT AUTO_INCREMENT PRIMARY KEY,
  ename VARCHAR(100) NOT NULL,
  title VARCHAR(50),
  phone VARCHAR(50),
  email VARCHAR(200)
);

CREATE TABLE External_Company (
  company_id INT AUTO_INCREMENT PRIMARY KEY,
  cname VARCHAR(100) NOT NULL,
  contact_person VARCHAR(100)
);

CREATE TABLE Campus_Area (
  area_id INT AUTO_INCREMENT PRIMARY KEY,
  aname VARCHAR(100) NOT NULL,
  status VARCHAR(50),
  location VARCHAR(200) NOT NULL,
  type VARCHAR(50)
);

CREATE TABLE Building (
  building_id INT AUTO_INCREMENT PRIMARY KEY,
  floors INT,
  area_id INT NOT NULL,
  FOREIGN KEY (area_id) REFERENCES Campus_Area(area_id)
);

CREATE TABLE Floor (
  floor_id INT AUTO_INCREMENT PRIMARY KEY,
  floor_number INT NOT NULL,
  building_id INT NOT NULL,
  FOREIGN KEY (building_id) REFERENCES Building(building_id) ON DELETE RESTRICT
);

CREATE TABLE Room (
  room_id INT AUTO_INCREMENT PRIMARY KEY,
  room_number VARCHAR(50) NOT NULL,
  capacity INT DEFAULT 20,
  type VARCHAR(50),
  floor_id INT NOT NULL,
  FOREIGN KEY (floor_id) REFERENCES Floor(floor_id) ON DELETE RESTRICT
);

CREATE TABLE Worker (
  worker_id INT AUTO_INCREMENT PRIMARY KEY,
  wname VARCHAR(100) NOT NULL,
  email VARCHAR(200),
  phone VARCHAR(50),
  manager_id INT NOT NULL,
  FOREIGN KEY (manager_id) REFERENCES Manager(manager_id) 
);

CREATE TABLE Maintenance_Activity (
  activity_id INT AUTO_INCREMENT PRIMARY KEY,
  type ENUM('Cleaning','Repairing','Weather-related'),
  status VARCHAR(50),
  location VARCHAR(200) NOT NULL,
  start_date DATE,
  end_date DATE
);

CREATE TABLE Chemical (
  chemical_id INT AUTO_INCREMENT PRIMARY KEY,
  chname VARCHAR(100) NOT NULL,
  hazardous_level VARCHAR(50),
  storage_location VARCHAR(200)
);

CREATE TABLE Contract (
  contract_id INT AUTO_INCREMENT PRIMARY KEY,
  cost DECIMAL(10,2),
  start_date DATE,
  end_date DATE,
  activity_id INT NOT NULL,
  company_id INT NOT NULL,
  FOREIGN KEY (activity_id) REFERENCES Maintenance_Activity(activity_id),
  FOREIGN KEY (company_id) REFERENCES External_Company(company_id) ON DELETE RESTRICT
);

CREATE TABLE Manages (
  manager_id INT NOT NULL,
  officer_id INT NOT NULL,
  PRIMARY KEY (manager_id, officer_id),
  FOREIGN KEY (manager_id) REFERENCES Manager(manager_id) ON DELETE RESTRICT,
  FOREIGN KEY (officer_id) REFERENCES Executive_officer(officer_id) ON DELETE RESTRICT
);

CREATE TABLE Contacts_with (
  company_id INT NOT NULL,
  manager_id INT NOT NULL,
  PRIMARY KEY (company_id, manager_id),
  FOREIGN KEY (company_id) REFERENCES External_Company(company_id) ON DELETE RESTRICT,
  FOREIGN KEY (manager_id) REFERENCES Manager(manager_id) ON DELETE RESTRICT
);

CREATE TABLE Assigned_to (
  activity_id INT NOT NULL,
  worker_id INT NOT NULL,
  PRIMARY KEY (activity_id, worker_id),
  FOREIGN KEY (activity_id) REFERENCES Maintenance_Activity(activity_id) ON DELETE RESTRICT,
  FOREIGN KEY (worker_id) REFERENCES Worker(worker_id) ON DELETE RESTRICT
);

CREATE TABLE Uses (
  chemical_id INT NOT NULL,
  activity_id INT NOT NULL,
  amount DECIMAL(10,2),
  date DATE,
  PRIMARY KEY (chemical_id, activity_id, date),
  FOREIGN KEY (chemical_id) REFERENCES Chemical(chemical_id) ON DELETE RESTRICT,
  FOREIGN KEY (activity_id) REFERENCES Maintenance_Activity(activity_id) ON DELETE RESTRICT
);

DELIMITER $$
CREATE TRIGGER max_manager BEFORE INSERT ON Manager
FOR EACH ROW
BEGIN
    DECLARE c INT;
    SELECT COUNT(*) INTO c FROM Manager;
    IF c >= 4 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Manager limit reached!';
    END IF;
END$$

CREATE TRIGGER max_worker BEFORE INSERT ON Worker
FOR EACH ROW
BEGIN
    DECLARE c INT;
    SELECT COUNT(*) INTO c FROM Worker;
    IF c >= 25 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Worker limit reached!';
    END IF;
END$$
DELIMITER ;