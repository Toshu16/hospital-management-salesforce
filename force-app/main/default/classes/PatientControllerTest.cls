/**
 * Test class for PatientController.
 * Provides coverage for all CRUD operations and validation logic.
 */
@IsTest
private class PatientControllerTest {

    @TestSetup
    static void setupPermissions() {
        HospitalTestHelper.getPrivilegedUser();
    }

    /**
     * Creates a test patient record with sample data.
     * @return Patient__c test record (not inserted)
     */
    private static Patient__c buildTestPatient() {
        return new Patient__c(
            Patient_Name__c = 'John Doe',
            Gender__c = 'Male',
            DOB__c = Date.newInstance(1990, 5, 15),
            Phone__c = '5550100100',
            Email__c = 'john.doe@example.com',
            Address__c = '123 Main St'
        );
    }

    /**
     * Tests getPatients returns inserted patient records.
     */
    @IsTest
    static void testGetPatients() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            insert buildTestPatient();

            Test.startTest();
            List<Patient__c> patients = PatientController.getPatients();
            Test.stopTest();

            System.assertNotEquals(null, patients, 'Patient list should not be null');
            System.assertEquals(1, patients.size(), 'Should return one patient');
            System.assertEquals(
                'John Doe',
                patients[0].Patient_Name__c,
                'Patient name should match'
            );
        }
    }

    /**
     * Tests getPatientById returns the correct record.
     */
    @IsTest
    static void testGetPatientById() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Patient__c patient = buildTestPatient();
            insert patient;

            Test.startTest();
            Patient__c result = PatientController.getPatientById(patient.Id);
            Test.stopTest();

            System.assertNotEquals(null, result, 'Patient should not be null');
            System.assertEquals(patient.Id, result.Id, 'Ids should match');
            System.assertEquals(
                'John Doe',
                result.Patient_Name__c,
                'Patient name should match'
            );
        }
    }

    /**
     * Tests getPatientById throws when Id is null.
     */
    @IsTest
    static void testGetPatientByIdNullId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                PatientController.getPatientById(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests getPatientById throws when patient is not found.
     */
    @IsTest
    static void testGetPatientByIdNotFound() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Id fakeId = getFakePatientId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                PatientController.getPatientById(fakeId);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests createPatient inserts a valid record.
     */
    @IsTest
    static void testCreatePatient() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Patient__c patient = buildTestPatient();

            Test.startTest();
            Patient__c result = PatientController.createPatient(patient);
            Test.stopTest();

            System.assertNotEquals(null, result.Id, 'Record should have an Id');
            System.assertEquals(
                'John Doe',
                result.Patient_Name__c,
                'Patient name should match'
            );

            List<Patient__c> stored = [
                SELECT Id, Patient_Name__c
                FROM Patient__c
                WHERE Id = :result.Id
            ];
            System.assertEquals(1, stored.size(), 'Record should exist in database');
        }
    }

    /**
     * Tests createPatient validation when name is missing.
     */
    @IsTest
    static void testCreatePatientMissingName() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Patient__c patient = new Patient__c();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                PatientController.createPatient(patient);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests updatePatient modifies an existing record.
     */
    @IsTest
    static void testUpdatePatient() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Patient__c patient = buildTestPatient();
            insert patient;
            patient.Patient_Name__c = 'Jane Doe';
            patient.Phone__c = '5550200200';

            Test.startTest();
            Patient__c result = PatientController.updatePatient(patient);
            Test.stopTest();

            System.assertEquals('Jane Doe', result.Patient_Name__c);
            System.assertEquals('5550200200', result.Phone__c);
        }
    }

    /**
     * Tests updatePatient validation when Id is missing.
     */
    @IsTest
    static void testUpdatePatientMissingId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Patient__c patient = buildTestPatient();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                PatientController.updatePatient(patient);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests deletePatient removes a record.
     */
    @IsTest
    static void testDeletePatient() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Patient__c patient = buildTestPatient();
            insert patient;

            Test.startTest();
            PatientController.deletePatient(patient.Id);
            Test.stopTest();

            List<Patient__c> remaining = [
                SELECT Id
                FROM Patient__c
                WHERE Id = :patient.Id
            ];
            System.assertEquals(0, remaining.size(), 'Patient should be deleted');
        }
    }

    /**
     * Tests deletePatient validation when Id is null.
     */
    @IsTest
    static void testDeletePatientNullId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                PatientController.deletePatient(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests getPatientById throws when Id is not a Patient__c Id.
     */
    @IsTest
    static void testGetPatientByIdInvalidSObjectType() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                PatientController.getPatientById(UserInfo.getUserId());
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests createPatient validation when patient is null.
     */
    @IsTest
    static void testCreatePatientNullData() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                PatientController.createPatient(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests createPatient handles DML validation errors.
     */
    @IsTest
    static void testCreatePatientDmlFailure() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Patient__c patient = buildTestPatient();
            patient.Email__c = 'invalid-email';
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                PatientController.createPatient(patient);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests updatePatient handles DML validation errors.
     */
    @IsTest
    static void testUpdatePatientDmlFailure() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Patient__c patient = buildTestPatient();
            insert patient;
            patient.Email__c = 'invalid-email';
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                PatientController.updatePatient(patient);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests deletePatient handles record not found DML errors.
     */
    @IsTest
    static void testDeletePatientNotFound() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Id fakeId = getFakePatientId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                PatientController.deletePatient(fakeId);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests deletePatient validation when Id is not a Patient__c Id.
     */
    @IsTest
    static void testDeletePatientInvalidSObjectType() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                PatientController.deletePatient(UserInfo.getUserId());
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Generates a valid-format Patient__c Id that does not exist in the org.
     * @return Fake Patient__c Id
     */
    private static Id getFakePatientId() {
        String keyPrefix = Patient__c.SObjectType.getDescribe().getKeyPrefix();
        return (Id) (keyPrefix + '0'.repeat(12));
    }
}
