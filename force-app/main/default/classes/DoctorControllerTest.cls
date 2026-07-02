/**
 * Test class for DoctorController.
 * Provides coverage for all CRUD operations and validation logic.
 */
@IsTest
private class DoctorControllerTest {

    @TestSetup
    static void setupPermissions() {
        HospitalTestHelper.getPrivilegedUser();
    }

    /**
     * Creates a test doctor record with sample data.
     * @return Doctor__c test record (not inserted)
     */
    private static Doctor__c buildTestDoctor() {
        return new Doctor__c(
            Doctor_Name__c = 'Dr. Sarah Smith',
            Specialization__c = 'Cardiology',
            Experience__c = 10,
            Phone__c = '5550100200',
            Email__c = 'sarah.smith@hospital.com'
        );
    }

    /**
     * Tests getDoctors returns inserted doctor records.
     */
    @IsTest
    static void testGetDoctors() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            insert buildTestDoctor();

            Test.startTest();
            List<Doctor__c> doctors = DoctorController.getDoctors();
            Test.stopTest();

            System.assertNotEquals(null, doctors, 'Doctor list should not be null');
            System.assertEquals(1, doctors.size(), 'Should return one doctor');
            System.assertEquals(
                'Dr. Sarah Smith',
                doctors[0].Doctor_Name__c,
                'Doctor name should match'
            );
        }
    }

    /**
     * Tests getDoctorById returns the correct record.
     */
    @IsTest
    static void testGetDoctorById() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Doctor__c doctor = buildTestDoctor();
            insert doctor;

            Test.startTest();
            Doctor__c result = DoctorController.getDoctorById(doctor.Id);
            Test.stopTest();

            System.assertNotEquals(null, result, 'Doctor should not be null');
            System.assertEquals(doctor.Id, result.Id, 'Ids should match');
            System.assertEquals(
                'Dr. Sarah Smith',
                result.Doctor_Name__c,
                'Doctor name should match'
            );
        }
    }

    /**
     * Tests getDoctorById throws when Id is null.
     */
    @IsTest
    static void testGetDoctorByIdNullId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                DoctorController.getDoctorById(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests getDoctorById throws when doctor is not found.
     */
    @IsTest
    static void testGetDoctorByIdNotFound() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Id fakeId = getFakeDoctorId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                DoctorController.getDoctorById(fakeId);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests getDoctorById throws when Id is not a Doctor__c Id.
     */
    @IsTest
    static void testGetDoctorByIdInvalidSObjectType() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                DoctorController.getDoctorById(UserInfo.getUserId());
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests createDoctor inserts a valid record.
     */
    @IsTest
    static void testCreateDoctor() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Doctor__c doctor = buildTestDoctor();

            Test.startTest();
            Doctor__c result = DoctorController.createDoctor(doctor);
            Test.stopTest();

            System.assertNotEquals(null, result.Id, 'Record should have an Id');
            System.assertEquals(
                'Dr. Sarah Smith',
                result.Doctor_Name__c,
                'Doctor name should match'
            );

            List<Doctor__c> stored = [
                SELECT Id, Doctor_Name__c
                FROM Doctor__c
                WHERE Id = :result.Id
            ];
            System.assertEquals(1, stored.size(), 'Record should exist in database');
        }
    }

    /**
     * Tests createDoctor validation when name is missing.
     */
    @IsTest
    static void testCreateDoctorMissingName() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Doctor__c doctor = new Doctor__c();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                DoctorController.createDoctor(doctor);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests createDoctor validation when doctor is null.
     */
    @IsTest
    static void testCreateDoctorNullData() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                DoctorController.createDoctor(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests createDoctor handles DML errors for invalid lookup references.
     */
    @IsTest
    static void testCreateDoctorDmlFailure() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Doctor__c doctor = buildTestDoctor();
            doctor.Appointment__c = getFakeAppointmentId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                DoctorController.createDoctor(doctor);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests updateDoctor modifies an existing record.
     */
    @IsTest
    static void testUpdateDoctor() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Doctor__c doctor = buildTestDoctor();
            insert doctor;
            doctor.Doctor_Name__c = 'Dr. Sarah Johnson';
            doctor.Phone__c = '5550200300';

            Test.startTest();
            Doctor__c result = DoctorController.updateDoctor(doctor);
            Test.stopTest();

            System.assertEquals('Dr. Sarah Johnson', result.Doctor_Name__c);
            System.assertEquals('5550200300', result.Phone__c);
        }
    }

    /**
     * Tests updateDoctor validation when Id is missing.
     */
    @IsTest
    static void testUpdateDoctorMissingId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Doctor__c doctor = buildTestDoctor();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                DoctorController.updateDoctor(doctor);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests updateDoctor handles DML errors when record does not exist.
     */
    @IsTest
    static void testUpdateDoctorDmlFailure() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Doctor__c doctor = buildTestDoctor();
            doctor.Id = getFakeDoctorId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                DoctorController.updateDoctor(doctor);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests deleteDoctor removes a record.
     */
    @IsTest
    static void testDeleteDoctor() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Doctor__c doctor = buildTestDoctor();
            insert doctor;

            Test.startTest();
            DoctorController.deleteDoctor(doctor.Id);
            Test.stopTest();

            List<Doctor__c> remaining = [
                SELECT Id
                FROM Doctor__c
                WHERE Id = :doctor.Id
            ];
            System.assertEquals(0, remaining.size(), 'Doctor should be deleted');
        }
    }

    /**
     * Tests deleteDoctor validation when Id is null.
     */
    @IsTest
    static void testDeleteDoctorNullId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                DoctorController.deleteDoctor(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests deleteDoctor handles record not found DML errors.
     */
    @IsTest
    static void testDeleteDoctorNotFound() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Id fakeId = getFakeDoctorId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                DoctorController.deleteDoctor(fakeId);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests deleteDoctor validation when Id is not a Doctor__c Id.
     */
    @IsTest
    static void testDeleteDoctorInvalidSObjectType() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                DoctorController.deleteDoctor(UserInfo.getUserId());
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Generates a valid-format Doctor__c Id that does not exist in the org.
     * @return Fake Doctor__c Id
     */
    private static Id getFakeDoctorId() {
        String keyPrefix = Doctor__c.SObjectType.getDescribe().getKeyPrefix();
        return (Id) (keyPrefix + '0'.repeat(12));
    }

    /**
     * Generates a valid-format Appointment__c Id that does not exist in the org.
     * @return Fake Appointment__c Id
     */
    private static Id getFakeAppointmentId() {
        String keyPrefix = Appointment__c.SObjectType.getDescribe().getKeyPrefix();
        return (Id) (keyPrefix + '0'.repeat(12));
    }
}
