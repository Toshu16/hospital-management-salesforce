/**
 * Test class for PatientTrigger and PatientTriggerHandler.
 * Provides coverage for patient status management logic.
 */
@IsTest
private class PatientTriggerHandlerTest {

    @TestSetup
    static void setupPermissions() {
        HospitalTestHelper.getPrivilegedUser();
    }

    /**
     * Creates a test appointment for patient status tests.
     * @return Inserted Appointment__c record
     */
    private static Appointment__c createTestAppointment() {
        Patient__c patient = new Patient__c(
            Patient_Name__c = 'Appt Seed Patient',
            Phone__c = '5550100999',
            Status__c = 'Registered'
        );
        insert patient;

        Doctor__c doctor = new Doctor__c(
            Doctor_Name__c = 'Dr. Status Doctor',
            Phone__c = '5550100888'
        );
        insert doctor;

        Appointment__c appointment = new Appointment__c(
            Patient__c = patient.Id,
            Doctor__c = doctor.Id,
            Appointment_Date__c = Date.today().addDays(5),
            Appointment_Time__c = Time.newInstance(9, 0, 0, 0),
            Status__c = 'Scheduled'
        );
        insert appointment;

        return appointment;
    }

    /**
     * Creates a test patient record with sample data.
     * @return Patient__c test record (not inserted)
     */
    private static Patient__c buildTestPatient() {
        return new Patient__c(
            Patient_Name__c = 'Trigger Patient',
            Phone__c = '5550100100'
        );
    }

    /**
     * Tests default status is set on insert when status is blank.
     */
    @IsTest
    static void testDefaultStatusOnInsert() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Patient__c patient = buildTestPatient();

            Test.startTest();
            insert patient;
            Test.stopTest();

            Patient__c stored = [
                SELECT Status__c
                FROM Patient__c
                WHERE Id = :patient.Id
            ];

            System.assertEquals(
                'Registered',
                stored.Status__c,
                'Default status should be Registered'
            );
        }
    }

    /**
     * Tests provided status is not overwritten on insert.
     */
    @IsTest
    static void testStatusPreservedOnInsert() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Patient__c patient = buildTestPatient();
            patient.Status__c = 'Critical';

            Test.startTest();
            insert patient;
            Test.stopTest();

            Patient__c stored = [
                SELECT Status__c
                FROM Patient__c
                WHERE Id = :patient.Id
            ];

            System.assertEquals('Critical', stored.Status__c);
        }
    }

    /**
     * Tests status is Scheduled when appointment is set on insert.
     */
    @IsTest
    static void testScheduledStatusOnInsertWithAppointment() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = createTestAppointment();
            Patient__c patient = buildTestPatient();
            patient.Patient_Name__c = 'Patient w/ Appt';
            patient.Phone__c = '5550100111';
            patient.Appointment__c = appointment.Id;

            Test.startTest();
            insert patient;
            Test.stopTest();

            Patient__c stored = [
                SELECT Status__c, Appointment__c
                FROM Patient__c
                WHERE Id = :patient.Id
            ];

            System.assertEquals('Scheduled', stored.Status__c);
            System.assertEquals(appointment.Id, stored.Appointment__c);
        }
    }

    /**
     * Tests status changes to Scheduled when appointment is linked on update.
     */
    @IsTest
    static void testStatusScheduledOnAppointmentAssignment() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = createTestAppointment();
            Patient__c patient = buildTestPatient();
            insert patient;

            patient.Appointment__c = appointment.Id;

            Test.startTest();
            update patient;
            Test.stopTest();

            Patient__c stored = [
                SELECT Status__c
                FROM Patient__c
                WHERE Id = :patient.Id
            ];

            System.assertEquals('Scheduled', stored.Status__c);
        }
    }

    /**
     * Tests status reverts to Registered when appointment is removed on update.
     */
    @IsTest
    static void testStatusRegisteredOnAppointmentRemoval() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Appointment__c appointment = createTestAppointment();
            Patient__c patient = buildTestPatient();
            patient.Appointment__c = appointment.Id;
            insert patient;

            patient.Appointment__c = null;

            Test.startTest();
            update patient;
            Test.stopTest();

            Patient__c stored = [
                SELECT Status__c, Appointment__c
                FROM Patient__c
                WHERE Id = :patient.Id
            ];

            System.assertEquals('Registered', stored.Status__c);
            System.assertEquals(null, stored.Appointment__c);
        }
    }

    /**
     * Tests bulk insert assigns default status to all patients.
     */
    @IsTest
    static void testBulkInsertDefaultStatus() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            List<Patient__c> patients = new List<Patient__c>{
                buildTestPatient(),
                new Patient__c(
                    Patient_Name__c = 'Bulk Patient 2',
                    Phone__c = '5550100200'
                )
            };

            Test.startTest();
            insert patients;
            Test.stopTest();

            for (Patient__c storedPatient : [
                SELECT Status__c
                FROM Patient__c
                WHERE Id IN :patients
            ]) {
                System.assertEquals(
                    'Registered',
                    storedPatient.Status__c,
                    'Bulk patients should default to Registered'
                );
            }
        }
    }

    /**
     * Tests handler before insert directly.
     */
    @IsTest
    static void testHandlerBeforeInsert() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            List<Patient__c> patients = new List<Patient__c>{ buildTestPatient() };

            Test.startTest();
            new PatientTriggerHandler().beforeInsert(patients);
            insert patients;
            Test.stopTest();

            System.assertEquals('Registered', patients[0].Status__c);
        }
    }
}
