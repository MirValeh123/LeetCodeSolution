CREATE DATABASE normalizationDB;
GO
USE normalizationDB;
GO
CREATE TABLE Departments(
Id INT PRIMARY KEY ,
FullName NVARCHAR(100) NOT NULL,
created_at DATETIME DEFAULT GETDATE()
);
CREATE TABLE Students(
Id INT PRIMARY KEY ,
FullName NVARCHAR(100) NOT NULL,
Email NVARCHAR(100) NOT NULL,
Birthday DATE,
created_at  DATETIME DEFAULT GETDATE(),
department_id INT FOREIGN KEY REFERENCES Departments(id)
);
CREATE TABLE Teachers(
Id INT PRIMARY KEY,
FullName NVARCHAR(100) NOT NULL,
Email NVARCHAR(100) UNIQUE,
department_id INT FOREIGN KEY REFERENCES Departments(id)
);
INSERT INTO Departments (Id, FullName)
VALUES
(1, 'Information Technology'),
(2, 'Finance'),
(3, 'Human Resources');

INSERT INTO Students
(Id, FullName, Email, Birthday, department_id)
VALUES
(1, 'Ali Hasanov',  'ali@mail.com',   '2000-01-15', 1),
(2, 'Veli Memmedov','veli@mail.com',  '1999-05-20', 2),
(3, 'Aysel Kerimova','aysel@mail.com','2001-07-10', 1),
(4, 'Nigar Abbasova','nigar@mail.com','2000-12-01', 3);
INSERT INTO Teachers
(Id, FullName, Email, department_id)
VALUES
(1, 'Rashad Aliyev', 'rashad@mail.com', 1),
(2, 'Leyla Mammadova','leyla@mail.com', 2),
(3, 'Orxan Karimov',  'orxan@mail.com', 1);
CREATE VIEW vw_StudentwithDepartment
AS
SELECT
    s.Id,
    s.FullName,
    s.Email, 
    s.Birthday,
    d.FullName AS DepartmentName,
    s.created_at
FROM Students s
INNER JOIN Departments d
    ON s.department_id = d.Id;
SELECT * FROM vw_StudentwithDepartment;
CREATE VIEW vw_TeacherwithDepartment
AS
SELECT
t.Id,
t.FullName,
t.Email,
d.FullName AS DepartmentName
FROM Teachers t
INNER JOIN Departments d
ON t.department_id = d.Id;
SELECT * FROM vw_TeacherwithDepartment;
CREATE VIEW vw_Students
AS
SELECT FullName ,Birthday
FROM Students
WHERE Birthday > '1999-01-01';
SELECT * FROM vw_Students;
CREATE PROCEDURE AddDepartments
@Id INT,
@FullName NVARCHAR(100)
AS
BEGIN
INSERT INTO Departments(Id,FullName)
VALUES (@Id,@FullName);
PRINT 'Department ugurla elave edildi.';
END;
EXEC  AddDepartments 4,'Analytics';
SELECT * FROM Departments;
CREATE PROCEDURE UpdateDepartments
@Id INT,
@FullName NVARCHAR(100)
AS
BEGIN
    UPDATE dbo.Departments
    SET FullName = @FullName
    WHERE Id = @Id;
END;
EXEC UpdateDepartments 2, 'IT Support';
CREATE PROCEDURE DeleteDepartment
@Id INT
AS
BEGIN
    DELETE FROM dbo.Departments
    WHERE Id = @Id;

    PRINT 'Department silindi.';
END;
EXEC DeleteDepartment 3;
--SCALAR FUNCTION   
CREATE FUNCTION dbo.GetStudentName(@StudentId INT)
RETURNS NVARCHAR(100)
AS
BEGIN
DECLARE @Name NVARCHAR(100);
SELECT @Name = FullName
 FROM Students 
    WHERE Id = @StudentId;

    RETURN ISNULL(@Name, 'Tapılmadı');
END;
SELECT dbo.GetStudentName(1);  
SELECT dbo.GetStudentName(3); 
SELECT dbo.GetStudentName(6); 
--INLINE TABLE-VALUED FUNCTION
CREATE FUNCTION dbo.GetStudentsByDepartment(@DepartmentId INT)
RETURNS TABLE
AS
RETURN
(
SELECT Id,FullName,Email
FROM Students
WHERE department_id=@DepartmentId
);
SELECT * FROM dbo.GetStudentsByDepartment(1);
SELECT * FROM dbo.GetStudentsByDepartment(2);
--MULTI-STATEMENT TABLE-VALUED FUNCTION
CREATE FUNCTION fn_GetAllUsersInfo()
RETURNS @Result TABLE
(
    FullName   NVARCHAR(100),
    Email      NVARCHAR(100),
    Role       NVARCHAR(20),
    Department NVARCHAR(100)
)
AS
BEGIN
    INSERT INTO @Result
    SELECT s.FullName, s.Email, 'Student', d.FullName
    FROM Students s
    LEFT JOIN Departments d ON s.department_id = d.Id;

    INSERT INTO @Result
    SELECT t.FullName, t.Email, 'Teacher', d.FullName
    FROM Teachers t
    LEFT JOIN Departments d ON t.department_id = d.Id;

    RETURN;
END;
SELECT * FROM dbo.fn_GetAllUsersInfo();
-- TRIGGER
--AFTER INSERT
CREATE TRIGGER trg_Students_AfterInsert
ON Students
AFTER INSERT
AS
BEGIN
DECLARE @FullName NVARCHAR(100);
SELECT @FullName = FullName FROM inserted;
PRINT 'Yeni sutun elave olundu.';
END;
INSERT INTO Students (Id, FullName, Email, Birthday, department_id)
VALUES (5, 'Kamran Huseynov', 'kamran@mail.com', '2002-03-25', 1);

--AFTER UPDATE
CREATE TRIGGER trg_StudentsAfterUpdate
ON Students
AFTER UPDATE
AS
BEGIN
PRINT 'Məlumat yeniləndi'
END;
UPDATE Students
SET FullName ='Ali Mammadov'
WHERE Id = 1;
SELECT * FROM Students;
--AFTER DELETE
CREATE TRIGGER trg_AfterDelete ON Students
AFTER DELETE
AS
BEGIN
PRINT 'Telebe silindi.';
END;
DELETE FROM Students WHERE Id =4;
