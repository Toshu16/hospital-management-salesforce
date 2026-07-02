/**
 * Test class for AppointmentTrigger and AppointmentTriggerHandler.
 * Provides coverage for validation and duplicate prevention logic.
 */
@IsTest
private class AppointmentTriggerHandlerTest {

    /**
     * Creates test patient and doctor records for appointment tests.
     */
    @TestSetup
    static void setupTestData() {
        HospitalTestHelper.getPrivilegedUser();

        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            insert new Patient__c(
                Patient_Name__c = 'Trigger Patient',
                Phone__c = '5550100100'
            );
            insert new Doctor__c(
                Doctor_Name__c = 'Dr. Trigger Doctor',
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
            Appointment_Date__c = Date.today().addDays(3),
            Appointment_Time__c = Time.newInstance(10, 0, 0, 0),
            Status__c = 'Scheduled'
        );
    }

    /**
     * Tests successful appointment insert through the trigger.
     */
    @IsTest
    static void testBeforeInsertSuccess() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();

            Test.startTest();
            insert appointment;
            Test.stopTest();

            Appointment__c stored = [
                SELECT Id, Name, Appointment_Date__c, Appointment_Time__c
                FROM Appointment__c
                WHERE Id = :appointment.Id
            ];

            System.assertNotEquals(null, stored.Id, 'Appointment should be inserted');
            System.assertNotEquals(null, stored.Name, 'Appointment number should be generated');
        }
    }

    /**
     * Tests handler directly for successful before insert processing.
     */
    @IsTest
    static void testHandlerBeforeInsertSuccess() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            List<Appointment__c> appointments = new List<Appointment__c>{
                buildTestAppointment()
            };

            Test.startTest();
            new AppointmentTriggerHandler().beforeInsert(appointments);
            insert appointments;
            Test.stopTest();

            System.assertEquals(1, appointments.size(), 'One appointment should be processed');
        }
    }

    /**
     * Tests appointment date validation when date is null.
     */
    @IsTest
    static void testValidateAppointmentDateRequired() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();
            appointment.Appointment_Date__c = null;
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                insert appointment;
            } catch (DmlException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'Insert should fail when date is missing');
        }
    }

    /**
     * Tests appointment date validation when date is in the past.
     */
    @IsTest
    static void testValidateAppointmentDateInPast() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = buildTestAppointment();
            appointment.Appointment_Date__c = Date.today().addDays(-1);
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                insert appointment;
            } catch (DmlException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'Insert should fail for past appointment date');
        }
    }

    /**
     * Tests duplicate prevention against an existing appointment record.
     */
    @IsTest
    static void testPreventDuplicateExistingAppointment() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c existingAppointment = buildTestAppointment();
            insert existingAppointment;

            Appointment__c duplicateAppointment = buildTestAppointment();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                insert duplicateAppointment;
            } catch (DmlException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'Insert should fail for duplicate appointment');
        }
    }

    /**
     * Tests duplicate prevention within the same bulk insert batch.
     */
    @IsTest
    static void testPreventDuplicateInSameBatch() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c firstAppointment = buildTestAppointment();
            Appointment__c secondAppointment = buildTestAppointment();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                insert new List<Appointment__c>{
                    firstAppointment,
                    secondAppointment
                };
            } catch (DmlException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'Bulk insert should fail for duplicate appointments');
        }
    }

    /**
     * Tests bulk insert with unique appointments succeeds.
     */
    @IsTest
    static void testBulkInsertUniqueAppointments() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c firstAppointment = buildTestAppointment();
            Appointment__c secondAppointment = buildTestAppointment();
            secondAppointment.Appointment_Time__c = Time.newInstance(11, 0, 0, 0);

            Test.startTest();
            insert new List<Appointment__c>{
                firstAppointment,
                secondAppointment
            };
            Test.stopTest();

            System.assertEquals(
                2,
                [SELECT COUNT() FROM Appointment__c],
                'Two unique appointments should be inserted'
            );
        }
    }

    /**
     * Tests appointments with different doctors at the same time are allowed.
     */
    @IsTest
    static void testDifferentDoctorsSameDateTimeAllowed() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Doctor__c secondDoctor = new Doctor__c(
                Doctor_Name__c = 'Dr. Second Doctor',
                Phone__c = '5550100300'
            );
            insert secondDoctor;

            Appointment__c firstAppointment = buildTestAppointment();
            insert firstAppointment;

            Appointment__c secondAppointment = buildTestAppointment();
            secondAppointment.Doctor__c = secondDoctor.Id;

            Test.startTest();
            insert secondAppointment;
            Test.stopTest();

            System.assertEquals(
                2,
                [SELECT COUNT() FROM Appointment__c],
                'Appointments for different doctors should be allowed'
            );
        }
    }
}
