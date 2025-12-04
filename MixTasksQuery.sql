--CREATE DATABASE MixTasksDb
--USE MixTasksDb

--1. Login üçün procedure yaratmaq (UserName & Password) – Username unikal olmalıdır,  Əgər cədvəldə əvvəlcədən istifadəçinin daxil etdiyi username mövcuddursa, bu  zaman bildiriş çıxarılsın. 
CREATE TABLE Users (
	Id INT IDENTITY(1,1) PRIMARY KEY,
	UserName NVARCHAR(50) UNIQUE NOT NULL,
	Password NVARCHAR(100) NOT NULL
);

CREATE PROCEDURE RegisterUser
	@UserName NVARCHAR(50),
	@Password NVARCHAR(100),
	@ConfirmPassword NVARCHAR(100)
AS
BEGIN
	IF EXISTS (SELECT 1 FROM Users WHERE UserName = @UserName)
	BEGIN
		PRINT 'Bu username artıq mövcuddur. Başqa username daxil edin!';
		RETURN;
	END
	IF @Password <> @ConfirmPassword
	BEGIN
		PRINT 'Şifrələr uyğun deyil! Zəhmət olmasa yenidən daxil edin.';
		RETURN;
	END

	INSERT INTO Users (UserName, Password)
	VALUES (@UserName, @Password)

	PRINT 'Qeydiyyat uğurla tamamlandı!';
END


EXEC RegisterUser 'ulvi','12345','12345';

-- Password Reset üçün procedure  
CREATE PROCEDURE ResetPassword
    @UserName NVARCHAR(50),
    @NewPassword NVARCHAR(100),
    @ConfirmPassword NVARCHAR(100)
AS
BEGIN
    -- Username varmı?
    IF NOT EXISTS (SELECT 1 FROM Users WHERE UserName = @UserName)
    BEGIN
        PRINT 'Bu username mövcud deyil!';
        RETURN;
    END

    -- Şifrə təsdiqi
    IF @NewPassword <> @ConfirmPassword
    BEGIN
        PRINT 'Yeni şifrələr uyğun deyil!';
        RETURN;
    END

    -- Şifrənin yenilənməsi
    UPDATE Users
    SET Password = @NewPassword
    WHERE UserName = @UserName

    PRINT 'Şifrə uğurla yeniləndi!';
END


--Tələbənin imtahan nəticəsinin yoxlanılması  

CREATE TABLE Students (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL
);
INSERT INTO Students (FullName)
VALUES ('Ülvi Abbaslı'), ('Emin Imamverdiyev'), ('Elcan Musali');


CREATE TABLE Exams (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    ExamName NVARCHAR(100) NOT NULL
);
INSERT INTO Exams (ExamName)
VALUES ('C# Console'), ('MS SQL'), ('ASP.NET Core');

CREATE TABLE ExamResults (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    StudentId INT NOT NULL,
    ExamId INT NOT NULL,
    Score INT CHECK(Score BETWEEN 0 AND 100), 

    FOREIGN KEY (StudentId) REFERENCES Students(Id),
    FOREIGN KEY (ExamId) REFERENCES Exams(Id)
);
INSERT INTO ExamResults (StudentId, ExamId, Score)
VALUES
(1, 1, 90),
(1, 2, 70),
(1, 3, 100),

(2, 1, 100),
(2, 2, 100),
(2, 3, 100),

(3, 1, 20),
(3, 2, 15),
(3, 3, 30);



CREATE PROCEDURE CheckStudentExamResult
	@StudentId INT,
	@ExamId INT
AS
BEGIN
	IF NOT EXISTS (SELECT 1 FROM Students WHERE Id = @StudentId)
	BEGIN
		PRINT 'Belə tələbə mövcud deyil!';
		RETURN;
	END

	IF NOT EXISTS (SELECT 1 FROM Exams WHERE Id = @ExamId)
	BEGIN
		PRINT 'Belə imtahan mövcud deyil!';
		RETURN;
	END

	IF NOT EXISTS (SELECT 1 FROM ExamResults WHERE StudentId = @StudentId AND ExamId = @ExamId)
	BEGIN
		PRINT 'Bu tələbənin bu imtahandan nəticəsi yoxdur!';
		RETURN;
	END

	SELECT 
		s.FullName AS Student,
		e.ExamName AS Exam,
		r.Score AS Result
	FROM ExamResults r
	JOIN Students s ON r.StudentId = s.Id
	JOIN Exams e ON r.ExamId = e.Id
	WHERE r.StudentId = @StudentId AND r.ExamId = @ExamId;
END


EXEC CheckStudentExamResult 1, 1;  



--4. User cədvəli üçün log cədvəlinin yaradılması 
CREATE TABLE UserLogs (
    LogId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT,
    UserName NVARCHAR(50),
    OperationType NVARCHAR(20), 
    OperationDate DATETIME DEFAULT GETDATE()
);
-- INSERT Logs
CREATE TRIGGER trg_User_Insert
ON Users
AFTER INSERT
AS
BEGIN
    INSERT INTO UserLogs(UserId, UserName, OperationType)
    SELECT Id, UserName, 'INSERT'
    FROM inserted;  
END

-- DELETE Logs
CREATE TRIGGER trg_User_Delete
ON Users
AFTER DELETE
AS
BEGIN
    INSERT INTO UserLogs(UserId, UserName, OperationType)
    SELECT Id, UserName, 'DELETE'
    FROM deleted;
END

-- UPDATE Logs
CREATE TRIGGER trg_User_Update
ON Users
AFTER DELETE
AS
BEGIN
    INSERT INTO UserLogs(UserId, UserName, OperationType)
    SELECT Id, UserName, 'UPDATE'
    FROM updated;
END

--Concat funksiyasının alternativinin yaradılması  

--2 yazidan otru
CREATE FUNCTION CONCAT_Alt2
(
    @str1 NVARCHAR(MAX),
    @str2 NVARCHAR(MAX)
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
    RETURN ISNULL(@str1,'') + ISNULL(@str2,'')
END
--Test
SELECT dbo.CONCAT_Alt2('Abbasli ', 'Ülvi') AS FullText;

-- 3 yazi
CREATE FUNCTION CONCAT_Alt3
(
    @str1 NVARCHAR(MAX),
    @str2 NVARCHAR(MAX),
    @str3 NVARCHAR(MAX)
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
    RETURN ISNULL(@str1,'') + ISNULL(@str2,'') + ISNULL(@str3,'')
END
--Test
SELECT dbo.CONCAT_Alt3('Abbasli ', 'Ülvi ', '23') AS FullText;

-- 4 yazi
CREATE FUNCTION CONCAT_Alt4
(
    @str1 NVARCHAR(MAX),
    @str2 NVARCHAR(MAX),
    @str3 NVARCHAR(MAX),
    @str4 NVARCHAR(MAX)
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
    RETURN ISNULL(@str1,'') + ISNULL(@str2,'') + ISNULL(@str3,'') + ISNULL(@str4,'')
END

--Test
SELECT dbo.CONCAT_Alt4('Abbasli ', 'Ülvi ', '23 ', 'Javascript') AS FullText;

-- 5 yazi
CREATE FUNCTION CONCAT_Alt5
(
    @str1 NVARCHAR(MAX),
    @str2 NVARCHAR(MAX),
    @str3 NVARCHAR(MAX),
    @str4 NVARCHAR(MAX),
    @str5 NVARCHAR(MAX)
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
    RETURN ISNULL(@str1,'') + ISNULL(@str2,'') + ISNULL(@str3,'') + ISNULL(@str4,'') + ISNULL(@str5,'')
END
--Test
SELECT dbo.CONCAT_Alt5('Abbasli ', 'Ülvi ', '23 ', 'Javascript ', 'C#') AS FullText;


--İşçinin aldığı maaşa görə vergi dəyərini hesablayan funksiyanın yaradılması 
CREATE TABLE Employees (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeName NVARCHAR(100) NOT NULL,
    Salary DECIMAL(18,2) NOT NULL
);

INSERT INTO Employees (EmployeeName, Salary)
VALUES
('Ülvi', 200),    -- :/ fakir
('Emin', 2000),
('Maksud', 4000),
('Elçin', 600);

CREATE FUNCTION CalculateTax
(
    @Salary DECIMAL(18,2)
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @Tax DECIMAL(18,2)

    IF @Salary <= 1000
        SET @Tax = @Salary * 0.10
    ELSE IF @Salary <= 3000
        SET @Tax = @Salary * 0.15
    ELSE IF @Salary <= 5000
        SET @Tax = @Salary * 0.20
    ELSE
        SET @Tax = @Salary * 0.25

    RETURN @Tax
END


SELECT 
    EmployeeName,
    Salary,
    dbo.CalculateTax(Salary) AS Tax
FROM Employees;

--Ən yüksək bal toplayan 3-cü tələbənin məlumatlarını göstərmək

WITH StudentTotal AS
(
    SELECT 
        s.Id,
        s.FullName,
        SUM(r.Score) AS TotalScore
    FROM Students s
    JOIN ExamResults r ON s.Id = r.StudentId
    GROUP BY s.Id, s.FullName
),
RankedStudents AS
(
    SELECT 
        *,
        ROW_NUMBER() OVER (ORDER BY TotalScore DESC) AS rn
    FROM StudentTotal
)
SELECT *
FROM RankedStudents
WHERE rn = 3;


--Hər fakültədən ən yüksək bal toplayan 3-cü tələbənin məlumatlarını göstərmək  

CREATE TABLE Faculty (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    FacultyName NVARCHAR(100) NOT NULL
);

INSERT INTO Faculty (FacultyName)
VALUES 
('Komputer Elmləri'),
('Riyaziyyat'),
('Fizika'),
('Elektronika'),
('Kimya');

ALTER TABLE Students
ADD CONSTRAINT FK_Students_Faculty
FOREIGN KEY (FacultyId) REFERENCES Faculty(Id);


DBCC CHECKIDENT ('Students', RESEED, 0);
DBCC CHECKIDENT ('Exams', RESEED, 0);
DBCC CHECKIDENT ('ExamResults', RESEED, 0);


WITH StudentTotal AS
(
    SELECT 
        s.Id AS StudentId,
        s.FullName,
        s.FacultyId,
        SUM(r.Score) AS TotalScore
    FROM Students s
    JOIN ExamResults r ON s.Id = r.StudentId
    GROUP BY s.Id, s.FullName, s.FacultyId
),
RankedStudents AS
(
    SELECT
        st.*,
        f.FacultyName,
        ROW_NUMBER() OVER (PARTITION BY st.FacultyId ORDER BY st.TotalScore DESC) AS rn
    FROM StudentTotal st
    JOIN Faculty f ON st.FacultyId = f.Id
)
SELECT StudentId, FullName, FacultyName, TotalScore
FROM RankedStudents
WHERE rn = 3
ORDER BY FacultyId;

