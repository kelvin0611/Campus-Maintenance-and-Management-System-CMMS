USE cmms;

INSERT INTO Executive_officer (ename, title, phone, email) VALUES
('Mary Wong', 'Chief Operating Officer', '45678912', 'MaryWong@university.edu.hk');

INSERT INTO Manager (mname, phone, email) VALUES
('John Lee', '12345678', 'JohnLee@university.edu.hk'),
('Alice Chan', '98765432', 'AliceChan@university.edu.hk'),
('Jason Wong', '12349876', 'JasonWong@university.edu.hk');

INSERT INTO Manages (manager_id, officer_id) VALUES
(1, 1),
(2, 1),
(3, 1);

INSERT INTO External_Company (cname, contact_person) VALUES
('ABC Company', 'Tommy Chan'),
('DEF Company', 'May Chan'),
('XYZ Company', 'Alex Chan');

INSERT INTO Contacts_with (company_id, manager_id) VALUES
(1, 1), 
(2, 2),  
(3, 3);  

INSERT INTO Campus_Area (aname, status, location, type) VALUES
('Square A', 'operational', 'Center of campus', 'square'),
('Gate A', 'operational', 'Front entrance', 'gate'),
('Gate B', 'operational', 'Back entrance', 'gate'),
('Square B', 'maintenance', 'West of campus', 'square');

INSERT INTO Building (floors, area_id) VALUES
(5, 1),
(4, 2),
(6, 3),
(3, 4);

INSERT INTO Floor (floor_number, building_id) VALUES
(1,1), (2,1), (3,1), (4,1), (5,1),
(1,2), (2,2), (3,2), (4,2),
(1,3), (2,3), (3,3), (4,3), (5,3), (6,3),
(1,4), (2,4), (3,4);

INSERT INTO Room (room_number, capacity, type, floor_id) VALUES
('S101', 80, 'Hall', 1),
('S102', 30, 'Lab', 2),
('S103', 40, 'Classroom', 3);

INSERT INTO Worker (wname, email, phone, manager_id) VALUES
('Mei Lee', '99999999', 'MeiLee@university.edu.hk', 1),
('Ho Chan', '88888888', 'HoChan@university.edu.hk', 2),
('Dick Wong', '77777777', 'DickWong@university.edu.hk', 3);

INSERT INTO Chemical (chname, hazardous_level, storage_location) VALUES
('Chemical X', 'low', 'Storage Room A'),
('Chemical Y', 'high', 'Storage Room B'),
('Chemical Z', 'medium', 'Storage Room A');

INSERT INTO Maintenance_Activity (type, status, location, start_date, end_date) VALUES
('Cleaning', 'scheduled', 'Room S101', '2025-12-05', '2025-12-06'),
('Repairing', 'scheduled', 'Building C', '2025-12-15', '2025-12-18'),
('Weather-related', 'completed', 'Gate B', '2024-11-20', '2024-11-22');

INSERT INTO Uses (chemical_id, activity_id, amount, date) VALUES
(1, 1, 15.5, '2025-12-05'),
(3, 3, 20.0, '2024-11-21');

INSERT INTO Assigned_to (activity_id, worker_id) VALUES
(1, 1), 
(2, 2), 
(3, 3);

INSERT INTO Contract (cost, start_date, end_date, activity_id, company_id) VALUES
(8500.00, '2025-12-05', '2025-12-05', 1, 1),
(12000.00, '2025-12-15', '2025-12-18', 2, 2);