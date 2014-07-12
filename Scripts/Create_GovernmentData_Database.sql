-- =============================================
-- Government Data Platform Database Schema
-- Created: 2026-02-03
-- Description: Multi-agency government data integration and citizen services database
-- =============================================

USE master;
GO

-- Create Database
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'GovernmentDataDB')
BEGIN
    CREATE DATABASE GovernmentDataDB
    ON (
        NAME = 'GovernmentDataDB_Data',
        FILENAME = 'C:\Data\GovernmentDataDB_Data.mdf',
        SIZE = 5GB,
        MAXSIZE = 100GB,
        FILEGROWTH = 512MB
    )
    LOG ON (
        NAME = 'GovernmentDataDB_Log',
        FILENAME = 'C:\Data\GovernmentDataDB_Log.ldf',
        SIZE = 1GB,
        MAXSIZE = 10GB,
        FILEGROWTH = 256MB
    );
END
GO

USE GovernmentDataDB;
GO

-- Create Schemas
CREATE SCHEMA federal AUTHORIZATION dbo;
CREATE SCHEMA state AUTHORIZATION dbo;
CREATE SCHEMA local AUTHORIZATION dbo;
CREATE SCHEMA citizen AUTHORIZATION dbo;
CREATE SCHEMA services AUTHORIZATION dbo;
CREATE SCHEMA compliance AUTHORIZATION dbo;
CREATE SCHEMA analytics AUTHORIZATION dbo;
CREATE SCHEMA staging AUTHORIZATION dbo;
CREATE SCHEMA reference AUTHORIZATION dbo;
CREATE SCHEMA audit AUTHORIZATION dbo;
GO

-- =============================================
-- REFERENCE DATA TABLES
-- =============================================

-- Government Agencies
CREATE TABLE reference.Agencies (
    AgencyID INT IDENTITY(1,1) PRIMARY KEY,
    AgencyCode NVARCHAR(20) NOT NULL UNIQUE,
    AgencyName NVARCHAR(200) NOT NULL,
    AgencyType NVARCHAR(50) NOT NULL, -- FEDERAL, STATE, LOCAL
    ParentAgencyID INT,
    JurisdictionLevel NVARCHAR(50) NOT NULL,
    ContactEmail NVARCHAR(255),
    ContactPhone NVARCHAR(20),
    Website NVARCHAR(500),
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (ParentAgencyID) REFERENCES reference.Agencies(AgencyID)
);

-- Service Categories
CREATE TABLE reference.ServiceCategories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryCode NVARCHAR(20) NOT NULL UNIQUE,
    CategoryName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(500),
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE()
);

-- Geographic Jurisdictions
CREATE TABLE reference.Jurisdictions (
    JurisdictionID INT IDENTITY(1,1) PRIMARY KEY,
    JurisdictionCode NVARCHAR(20) NOT NULL UNIQUE,
    JurisdictionName NVARCHAR(200) NOT NULL,
    JurisdictionType NVARCHAR(50) NOT NULL, -- FEDERAL, STATE, COUNTY, CITY
    ParentJurisdictionID INT,
    Population BIGINT,
    Area DECIMAL(15,2),
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (ParentJurisdictionID) REFERENCES reference.Jurisdictions(JurisdictionID)
);

-- =============================================
-- FEDERAL DATA TABLES
-- =============================================

-- Federal Programs
CREATE TABLE federal.Programs (
    ProgramID BIGINT IDENTITY(1,1) PRIMARY KEY,
    ProgramCode NVARCHAR(50) NOT NULL UNIQUE,
    ProgramName NVARCHAR(200) NOT NULL,
    AgencyID INT NOT NULL,
    ProgramType NVARCHAR(100) NOT NULL,
    FiscalYear INT NOT NULL,
    BudgetAllocated DECIMAL(18,2),
    BudgetSpent DECIMAL(18,2),
    BeneficiariesServed BIGINT,
    StartDate DATE,
    EndDate DATE,
    Status NVARCHAR(50) NOT NULL DEFAULT 'ACTIVE',
    Description NVARCHAR(2000),
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    ModifiedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (AgencyID) REFERENCES reference.Agencies(AgencyID)
);

-- Federal Grants
CREATE TABLE federal.Grants (
    GrantID BIGINT IDENTITY(1,1) PRIMARY KEY,
    GrantNumber NVARCHAR(50) NOT NULL UNIQUE,
    ProgramID BIGINT NOT NULL,
    RecipientName NVARCHAR(200) NOT NULL,
    RecipientType NVARCHAR(100) NOT NULL,
    GrantAmount DECIMAL(18,2) NOT NULL,
    AwardDate DATE NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Purpose NVARCHAR(2000),
    Status NVARCHAR(50) NOT NULL DEFAULT 'ACTIVE',
    JurisdictionID INT,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    ModifiedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (ProgramID) REFERENCES federal.Programs(ProgramID),
    FOREIGN KEY (JurisdictionID) REFERENCES reference.Jurisdictions(JurisdictionID)
);

-- =============================================
-- STATE DATA TABLES
-- =============================================

-- State Agencies
CREATE TABLE state.StateAgencies (
    StateAgencyID BIGINT IDENTITY(1,1) PRIMARY KEY,
    StateAgencyCode NVARCHAR(50) NOT NULL,
    StateAgencyName NVARCHAR(200) NOT NULL,
    JurisdictionID INT NOT NULL,
    AgencyType NVARCHAR(100) NOT NULL,
    Budget DECIMAL(18,2),
    EmployeeCount INT,
    HeadOfficer NVARCHAR(200),
    ContactEmail NVARCHAR(255),
    ContactPhone NVARCHAR(20),
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    ModifiedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (JurisdictionID) REFERENCES reference.Jurisdictions(JurisdictionID)
);

-- State Services
CREATE TABLE state.Services (
    ServiceID BIGINT IDENTITY(1,1) PRIMARY KEY,
    ServiceCode NVARCHAR(50) NOT NULL,
    ServiceName NVARCHAR(200) NOT NULL,
    StateAgencyID BIGINT NOT NULL,
    CategoryID INT NOT NULL,
    ServiceType NVARCHAR(100) NOT NULL,
    IsOnline BIT NOT NULL DEFAULT 0,
    ProcessingTime NVARCHAR(100),
    Fee DECIMAL(10,2) DEFAULT 0,
    RequiredDocuments NVARCHAR(2000),
    Description NVARCHAR(2000),
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    ModifiedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (StateAgencyID) REFERENCES state.StateAgencies(StateAgencyID),
    FOREIGN KEY (CategoryID) REFERENCES reference.ServiceCategories(CategoryID)
);

-- =============================================
-- LOCAL DATA TABLES
-- =============================================

-- Local Government Entities
CREATE TABLE local.LocalEntities (
    LocalEntityID BIGINT IDENTITY(1,1) PRIMARY KEY,
    EntityCode NVARCHAR(50) NOT NULL,
    EntityName NVARCHAR(200) NOT NULL,
    EntityType NVARCHAR(100) NOT NULL, -- CITY, COUNTY, TOWNSHIP, DISTRICT
    JurisdictionID INT NOT NULL,
    Population BIGINT,
    Budget DECIMAL(18,2),
    Mayor NVARCHAR(200),
    ContactEmail NVARCHAR(255),
    ContactPhone NVARCHAR(20),
    Website NVARCHAR(500),
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    ModifiedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (JurisdictionID) REFERENCES reference.Jurisdictions(JurisdictionID)
);

-- Local Services
CREATE TABLE local.LocalServices (
    LocalServiceID BIGINT IDENTITY(1,1) PRIMARY KEY,
    ServiceCode NVARCHAR(50) NOT NULL,
    ServiceName NVARCHAR(200) NOT NULL,
    LocalEntityID BIGINT NOT NULL,
    CategoryID INT NOT NULL,
    ServiceType NVARCHAR(100) NOT NULL,
    IsOnline BIT NOT NULL DEFAULT 0,
    ProcessingTime NVARCHAR(100),
    Fee DECIMAL(10,2) DEFAULT 0,
    Location NVARCHAR(500),
    Hours NVARCHAR(200),
    Description NVARCHAR(2000),
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    ModifiedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (LocalEntityID) REFERENCES local.LocalEntities(LocalEntityID),
    FOREIGN KEY (CategoryID) REFERENCES reference.ServiceCategories(CategoryID)
);

-- =============================================
-- CITIZEN DATA TABLES
-- =============================================

-- Citizens
CREATE TABLE citizen.Citizens (
    CitizenID BIGINT IDENTITY(1,1) PRIMARY KEY,
    CitizenNumber NVARCHAR(50) NOT NULL UNIQUE,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    DateOfBirth DATE,
    Gender NCHAR(1),
    Email NVARCHAR(255),
    Phone NVARCHAR(20),
    Address NVARCHAR(500),
    City NVARCHAR(100),
    State NVARCHAR(100),
    PostalCode NVARCHAR(20),
    JurisdictionID INT,
    RegistrationDate DATE NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    ModifiedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (JurisdictionID) REFERENCES reference.Jurisdictions(JurisdictionID)
);

-- Service Requests
CREATE TABLE services.ServiceRequests (
    RequestID BIGINT IDENTITY(1,1) PRIMARY KEY,
    RequestNumber NVARCHAR(50) NOT NULL UNIQUE,
    CitizenID BIGINT NOT NULL,
    ServiceType NVARCHAR(100) NOT NULL,
    AgencyID INT,
    RequestDate DATE NOT NULL,
    RequestDescription NVARCHAR(2000),
    Priority NVARCHAR(20) NOT NULL DEFAULT 'MEDIUM',
    Status NVARCHAR(50) NOT NULL DEFAULT 'SUBMITTED',
    AssignedTo NVARCHAR(200),
    ResolutionDate DATE,
    ResolutionDescription NVARCHAR(2000),
    SatisfactionRating INT, -- 1-5 scale
    ProcessingDays INT,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    ModifiedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (CitizenID) REFERENCES citizen.Citizens(CitizenID),
    FOREIGN KEY (AgencyID) REFERENCES reference.Agencies(AgencyID)
);

-- Citizen Interactions
CREATE TABLE services.CitizenInteractions (
    InteractionID BIGINT IDENTITY(1,1) PRIMARY KEY,
    CitizenID BIGINT NOT NULL,
    InteractionType NVARCHAR(100) NOT NULL,
    InteractionDate DATETIME2 NOT NULL,
    Channel NVARCHAR(50) NOT NULL, -- ONLINE, PHONE, IN_PERSON, EMAIL
    AgencyID INT,
    ServiceID BIGINT,
    Duration INT, -- in minutes
    Outcome NVARCHAR(100),
    Notes NVARCHAR(2000),
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (CitizenID) REFERENCES citizen.Citizens(CitizenID),
    FOREIGN KEY (AgencyID) REFERENCES reference.Agencies(AgencyID)
);

-- =============================================
-- COMPLIANCE TABLES
-- =============================================

-- Compliance Requirements
CREATE TABLE compliance.Requirements (
    RequirementID INT IDENTITY(1,1) PRIMARY KEY,
    RequirementCode NVARCHAR(50) NOT NULL UNIQUE,
    RequirementName NVARCHAR(200) NOT NULL,
    RequirementType NVARCHAR(100) NOT NULL,
    Description NVARCHAR(2000),
    Regulation NVARCHAR(500),
    EffectiveDate DATE NOT NULL,
    ExpirationDate DATE,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE()
);

-- Compliance Assessments
CREATE TABLE compliance.Assessments (
    AssessmentID BIGINT IDENTITY(1,1) PRIMARY KEY,
    AgencyID INT NOT NULL,
    RequirementID INT NOT NULL,
    AssessmentDate DATE NOT NULL,
    ComplianceStatus NVARCHAR(50) NOT NULL,
    ComplianceScore DECIMAL(5,2),
    Findings NVARCHAR(4000),
    Recommendations NVARCHAR(4000),
    NextAssessmentDate DATE,
    AssessedBy NVARCHAR(200),
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (AgencyID) REFERENCES reference.Agencies(AgencyID),
    FOREIGN KEY (RequirementID) REFERENCES compliance.Requirements(RequirementID)
);

-- =============================================
-- ANALYTICS TABLES
-- =============================================

-- Service Performance Metrics
CREATE TABLE analytics.ServicePerformance (
    MetricID BIGINT IDENTITY(1,1) PRIMARY KEY,
    ReportDate DATE NOT NULL,
    AgencyID INT NOT NULL,
    ServiceType NVARCHAR(100) NOT NULL,
    TotalRequests INT NOT NULL DEFAULT 0,
    CompletedRequests INT NOT NULL DEFAULT 0,
    AvgProcessingDays DECIMAL(8,2),
    AvgSatisfactionRating DECIMAL(3,2),
    OnlineRequestsPercent DECIMAL(5,2),
    CompletionRate DECIMAL(5,2),
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (AgencyID) REFERENCES reference.Agencies(AgencyID)
);

-- Citizen Engagement Metrics
CREATE TABLE analytics.CitizenEngagement (
    EngagementID BIGINT IDENTITY(1,1) PRIMARY KEY,
    ReportDate DATE NOT NULL,
    JurisdictionID INT NOT NULL,
    TotalCitizens BIGINT NOT NULL DEFAULT 0,
    ActiveCitizens BIGINT NOT NULL DEFAULT 0,
    NewRegistrations BIGINT NOT NULL DEFAULT 0,
    TotalInteractions BIGINT NOT NULL DEFAULT 0,
    OnlineInteractions BIGINT NOT NULL DEFAULT 0,
    EngagementRate DECIMAL(5,4),
    DigitalAdoptionRate DECIMAL(5,4),
    CreatedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (JurisdictionID) REFERENCES reference.Jurisdictions(JurisdictionID)
);

-- =============================================
-- STAGING TABLES
-- =============================================

-- Staging Federal Data
CREATE TABLE staging.FederalData (
    StagingID BIGINT IDENTITY(1,1) PRIMARY KEY,
    ProgramCode NVARCHAR(50),
    ProgramName NVARCHAR(200),
    AgencyCode NVARCHAR(20),
    FiscalYear INT,
    BudgetAllocated DECIMAL(18,2),
    BudgetSpent DECIMAL(18,2),
    BeneficiariesServed BIGINT,
    SourceSystem NVARCHAR(100),
    LoadDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    ProcessedFlag BIT DEFAULT 0,
    ErrorMessage NVARCHAR(1000)
);

-- Staging Service Requests
CREATE TABLE staging.ServiceRequests (
    StagingID BIGINT IDENTITY(1,1) PRIMARY KEY,
    RequestNumber NVARCHAR(50),
    CitizenNumber NVARCHAR(50),
    ServiceType NVARCHAR(100),
    AgencyCode NVARCHAR(20),
    RequestDate DATE,
    RequestDescription NVARCHAR(2000),
    Status NVARCHAR(50),
    SourceSystem NVARCHAR(100),
    LoadDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    ProcessedFlag BIT DEFAULT 0,
    ErrorMessage NVARCHAR(1000)
);

-- =============================================
-- AUDIT TABLES
-- =============================================

-- Processing Log
CREATE TABLE audit.ProcessingLog (
    LogID BIGINT IDENTITY(1,1) PRIMARY KEY,
    ProcessName NVARCHAR(200) NOT NULL,
    StartTime DATETIME2 NOT NULL,
    EndTime DATETIME2,
    Status NVARCHAR(50) NOT NULL,
    RecordsProcessed INT DEFAULT 0,
    RecordsSuccessful INT DEFAULT 0,
    RecordsError INT DEFAULT 0,
    ErrorMessage NVARCHAR(4000),
    CreatedBy NVARCHAR(100) NOT NULL DEFAULT SYSTEM_USER
);

-- Data Quality Log
CREATE TABLE audit.DataQualityLog (
    QualityLogID BIGINT IDENTITY(1,1) PRIMARY KEY,
    TableName NVARCHAR(200) NOT NULL,
    ColumnName NVARCHAR(200),
    QualityRule NVARCHAR(500) NOT NULL,
    RecordsChecked INT NOT NULL,
    RecordsFailed INT NOT NULL,
    FailureRate DECIMAL(5,4),
    CheckDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    CreatedBy NVARCHAR(100) NOT NULL DEFAULT SYSTEM_USER
);

-- =============================================
-- INDEXES FOR PERFORMANCE
-- =============================================

-- Service Requests indexes
CREATE NONCLUSTERED INDEX IX_ServiceRequests_CitizenID ON services.ServiceRequests(CitizenID);
CREATE NONCLUSTERED INDEX IX_ServiceRequests_RequestDate ON services.ServiceRequests(RequestDate);
CREATE NONCLUSTERED INDEX IX_ServiceRequests_Status ON services.ServiceRequests(Status);
CREATE NONCLUSTERED INDEX IX_ServiceRequests_AgencyID ON services.ServiceRequests(AgencyID);

-- Citizens indexes
CREATE NONCLUSTERED INDEX IX_Citizens_JurisdictionID ON citizen.Citizens(JurisdictionID);
CREATE NONCLUSTERED INDEX IX_Citizens_RegistrationDate ON citizen.Citizens(RegistrationDate);

-- Federal Programs indexes
CREATE NONCLUSTERED INDEX IX_Programs_AgencyID ON federal.Programs(AgencyID);
CREATE NONCLUSTERED INDEX IX_Programs_FiscalYear ON federal.Programs(FiscalYear);

-- Analytics indexes
CREATE NONCLUSTERED INDEX IX_ServicePerformance_ReportDate ON analytics.ServicePerformance(ReportDate);
CREATE NONCLUSTERED INDEX IX_CitizenEngagement_ReportDate ON analytics.CitizenEngagement(ReportDate);

-- =============================================
-- INITIAL REFERENCE DATA
-- =============================================

-- Insert Service Categories
INSERT INTO reference.ServiceCategories (CategoryCode, CategoryName, Description) VALUES
('PERMITS', 'Permits and Licenses', 'Business permits, professional licenses, and regulatory approvals'),
('BENEFITS', 'Social Benefits', 'Social services, welfare, and assistance programs'),
('TAXES', 'Tax Services', 'Tax filing, payments, and related services'),
('RECORDS', 'Public Records', 'Birth certificates, marriage licenses, and official documents'),
('UTILITIES', 'Public Utilities', 'Water, sewer, electricity, and waste management'),
('TRANSPORT', 'Transportation', 'Vehicle registration, driver licenses, and public transit'),
('HEALTH', 'Health Services', 'Public health programs and medical services'),
('EDUCATION', 'Education', 'Public education and educational support services'),
('SAFETY', 'Public Safety', 'Police, fire, emergency services, and safety programs'),
('PLANNING', 'Planning and Zoning', 'Urban planning, zoning, and development services');

-- Insert Jurisdictions
INSERT INTO reference.Jurisdictions (JurisdictionCode, JurisdictionName, JurisdictionType, Population) VALUES
('US', 'United States', 'FEDERAL', 331000000),
('US-CA', 'California', 'STATE', 39500000),
('US-TX', 'Texas', 'STATE', 29000000),
('US-FL', 'Florida', 'STATE', 21500000),
('US-NY', 'New York', 'STATE', 19800000),
('CA-LA', 'Los Angeles County', 'COUNTY', 10000000),
('TX-HAR', 'Harris County', 'COUNTY', 4700000),
('FL-MIA', 'Miami-Dade County', 'COUNTY', 2700000);

-- Insert Agencies
INSERT INTO reference.Agencies (AgencyCode, AgencyName, AgencyType, JurisdictionLevel, ContactEmail) VALUES
('DHS', 'Department of Homeland Security', 'FEDERAL', 'FEDERAL', 'info@dhs.gov'),
('SSA', 'Social Security Administration', 'FEDERAL', 'FEDERAL', 'info@ssa.gov'),
('IRS', 'Internal Revenue Service', 'FEDERAL', 'FEDERAL', 'info@irs.gov'),
('DMV-CA', 'California Department of Motor Vehicles', 'STATE', 'STATE', 'info@dmv.ca.gov'),
('DOT-TX', 'Texas Department of Transportation', 'STATE', 'STATE', 'info@txdot.gov'),
('HEALTH-FL', 'Florida Department of Health', 'STATE', 'STATE', 'info@flhealth.gov');

-- Insert Compliance Requirements
INSERT INTO compliance.Requirements (RequirementCode, RequirementName, RequirementType, Description, EffectiveDate) VALUES
('FOIA', 'Freedom of Information Act', 'TRANSPARENCY', 'Public access to government information', '1967-07-04'),
('ADA', 'Americans with Disabilities Act', 'ACCESSIBILITY', 'Accessibility compliance for public services', '1990-07-26'),
('PRIVACY', 'Privacy Act Compliance', 'DATA_PROTECTION', 'Protection of personal information', '1974-12-31'),
('SECURITY', 'Information Security Standards', 'CYBERSECURITY', 'Government information security requirements', '2002-12-17');

PRINT 'Government Data Platform Database schema created successfully.';
GO