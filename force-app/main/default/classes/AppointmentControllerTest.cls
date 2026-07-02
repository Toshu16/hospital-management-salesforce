/**
 * Test class for AppointmentController.
 * Provides coverage for all CRUD operations and validation logic.
 */
@IsTest
private class AppointmentControllerTest {

    /**
     * Creates test patient and doctor records for appointment tests.
     */
    @TestSetup
    static void setupTestData() {
        HospitalTestHelper.getPrivilegedUser();

        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            insert new Patient__c(
                Patient_Name__c = 'Test Patient',
                Phone__c = '5550100100'
            );
            insert new Doctor__c(
                Doctor_Name__c = 'Dr. Test Doctor',
                Phone__c = '5550100200'
            );
        }
    }

    /**
     * Retrieves the test patient record from setup data.
     * @return Patient__c test record
     */
    private static Patient__c getTestPatient() {
        return [SELECT Id FROM Patient__c LIMIT 1];
    }

    /**
     * Retrieves the test doctor record from setup data.
     * @return Doctor__c test record
     */
    private static Doctor__c getTestDoctor() {
        return [SELECT Id FROM Doctor__c LIMIT 1];
    }

    /**
     * Creates a test appointment record with sample data.
     * @return Appointment__c test record (not inserted)
     */
    private static Appointment__c buildTestAppointment() {
        return new Appointment__c(
            Patient__c = getTestPatient().Id,
            Doctor__c = getTestDoctor().Id,
            Appointment_Date__c = Date.today().addDays(7),
            Appointment_Time__c = Time.newInstance(10, 30, 0, 0),
            Status__c = 'Scheduled'
        );
    }

    /**
     * Tests getAppointments returns inserted appointment records.
     */
    @IsTest
    static void testGetAppointments() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            insert buildTestAppointment();

            Test.startTest();
            List<Appointment__c> appointments = AppointmentController.getAppointments();
            Test.stopTest();

            System.assertNotEquals(
                null,
                appointments,
                'Appointment list should not be null'
            );
            System.assertEquals(1, appointments.size(), 'Should return one appointment');
        }
    }

    /**
     * Tests getAppointmentById returns the correct record.
     */
    @IsTest
    static void testGetAppointmentById() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();
            insert appointment;

            Test.startTest();
            Appointment__c result = AppointmentController.getAppointmentById(
                appointment.Id
            );
            Test.stopTest();

            System.assertNotEquals(null, result, 'Appointment should not be null');
            System.assertEquals(appointment.Id, result.Id, 'Ids should match');
            System.assertEquals('Scheduled', result.Status__c, 'Status should match');
        }
    }

    /**
     * Tests getAppointmentById throws when Id is null.
     */
    @IsTest
    static void testGetAppointmentByIdNullId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.getAppointmentById(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests getAppointmentById throws when appointment is not found.
     */
    @IsTest
    static void testGetAppointmentByIdNotFound() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Id fakeId = getFakeAppointmentId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.getAppointmentById(fakeId);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests getAppointmentById throws when Id is not an Appointment__c Id.
     */
    @IsTest
    static void testGetAppointmentByIdInvalidSObjectType() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.getAppointmentById(UserInfo.getUserId());
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests getAppointmentsByPatient returns matching records.
     */
    @IsTest
    static void testGetAppointmentsByPatient() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();
            insert appointment;
            Id patientId = appointment.Patient__c;

            Test.startTest();
            List<Appointment__c> results =
                AppointmentController.getAppointmentsByPatient(patientId);
            Test.stopTest();

            System.assertEquals(1, results.size(), 'Should return one appointment');
            System.assertEquals(patientId, results[0].Patient__c);
        }
    }

    /**
     * Tests getAppointmentsByPatient throws when patient Id is null.
     */
    @IsTest
    static void testGetAppointmentsByPatientNullId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.getAppointmentsByPatient(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests getAppointmentsByPatient throws when Id is not a Patient__c Id.
     */
    @IsTest
    static void testGetAppointmentsByPatientInvalidSObjectType() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.getAppointmentsByPatient(UserInfo.getUserId());
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests getAppointmentsByDoctor returns matching records.
     */
    @IsTest
    static void testGetAppointmentsByDoctor() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();
            insert appointment;
            Id doctorId = appointment.Doctor__c;

            Test.startTest();
            List<Appointment__c> results =
                AppointmentController.getAppointmentsByDoctor(doctorId);
            Test.stopTest();

            System.assertEquals(1, results.size(), 'Should return one appointment');
            System.assertEquals(doctorId, results[0].Doctor__c);
        }
    }

    /**
     * Tests getAppointmentsByDoctor throws when doctor Id is null.
     */
    @IsTest
    static void testGetAppointmentsByDoctorNullId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.getAppointmentsByDoctor(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests getAppointmentsByDoctor throws when Id is not a Doctor__c Id.
     */
    @IsTest
    static void testGetAppointmentsByDoctorInvalidSObjectType() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.getAppointmentsByDoctor(UserInfo.getUserId());
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests createAppointment inserts a valid record.
     */
    @IsTest
    static void testCreateAppointment() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();

            Test.startTest();
            Appointment__c result = AppointmentController.createAppointment(
                appointment
            );
            Test.stopTest();

            System.assertNotEquals(null, result.Id, 'Record should have an Id');
            System.assertEquals('Scheduled', result.Status__c);

            List<Appointment__c> stored = [
                SELECT Id
                FROM Appointment__c
                WHERE Id = :result.Id
            ];
            System.assertEquals(1, stored.size(), 'Record should exist in database');
        }
    }

    /**
     * Tests createAppointment validation when patient is missing.
     */
    @IsTest
    static void testCreateAppointmentMissingPatient() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();
            appointment.Patient__c = null;
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.createAppointment(appointment);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests createAppointment validation when appointment is null.
     */
    @IsTest
    static void testCreateAppointmentNullData() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.createAppointment(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests createAppointment handles DML errors for invalid lookup references.
     */
    @IsTest
    static void testCreateAppointmentDmlFailure() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();
            appointment.Patient__c = getFakePatientId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.createAppointment(appointment);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests updateAppointment modifies an existing record.
     */
    @IsTest
    static void testUpdateAppointment() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();
            insert appointment;
            appointment.Status__c = 'Completed';

            Test.startTest();
            Appointment__c result = AppointmentController.updateAppointment(
                appointment
            );
            Test.stopTest();

            System.assertEquals('Completed', result.Status__c);
        }
    }

    /**
     * Tests updateAppointment validation when Id is missing.
     */
    @IsTest
    static void testUpdateAppointmentMissingId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.updateAppointment(appointment);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests updateAppointment handles DML errors when record does not exist.
     */
    @IsTest
    static void testUpdateAppointmentDmlFailure() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();
            appointment.Id = getFakeAppointmentId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.updateAppointment(appointment);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests deleteAppointment removes a record.
     */
    @IsTest
    static void testDeleteAppointment() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();
            insert appointment;

            Test.startTest();
            AppointmentController.deleteAppointment(appointment.Id);
            Test.stopTest();

            List<Appointment__c> remaining = [
                SELECT Id
                FROM Appointment__c
                WHERE Id = :appointment.Id
            ];
            System.assertEquals(0, remaining.size(), 'Appointment should be deleted');
        }
    }

    /**
     * Tests deleteAppointment validation when Id is null.
     */
    @IsTest
    static void testDeleteAppointmentNullId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.deleteAppointment(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests deleteAppointment handles record not found DML errors.
     */
    @IsTest
    static void testDeleteAppointmentNotFound() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Id fakeId = getFakeAppointmentId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.deleteAppointment(fakeId);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests deleteAppointment validation when Id is not an Appointment__c Id.
     */
    @IsTest
    static void testDeleteAppointmentInvalidSObjectType() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                AppointmentController.deleteAppointment(UserInfo.getUserId());
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Generates a valid-format Appointment__c Id that does not exist in the org.
     * @return Fake Appointment__c Id
     */
    private static Id getFakeAppointmentId() {
        String keyPrefix = Appointment__c.SObjectType.getDescribe().getKeyPrefix();
        return (Id) (keyPrefix + '0'.repeat(12));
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
