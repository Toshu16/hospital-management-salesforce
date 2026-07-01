/**
 * Service layer for Appointment__c business logic and data access.
 */
public with sharing class AppointmentService {

    private static final String APPOINTMENT_FIELDS =
        'Id, Name, Appointment_Date__c, Appointment_Time__c, Status__c, ' +
        'Patient__c, Doctor__c, CreatedDate, LastModifiedDate';

    /**
     * Retrieves all appointment records ordered by date and time.
     * @return List of Appointment__c records
     */
    public static List<Appointment__c> getAppointments() {
        try {
            String query =
                'SELECT ' + APPOINTMENT_FIELDS +
                ' FROM Appointment__c ORDER BY Appointment_Date__c ASC, Appointment_Time__c ASC';
            return (List<Appointment__c>) HospitalUtility.queryRecords(query);
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to retrieve appointments'
            );
        }
    }

    /**
     * Retrieves a single appointment by Salesforce Id.
     * @param appointmentId Salesforce Id of the appointment record
     * @return Appointment__c record
     */
    public static Appointment__c getAppointmentById(Id appointmentId) {
        try {
            HospitalUtility.validateRecordId(
                appointmentId,
                Appointment__c.SObjectType,
                'Appointment'
            );

            List<Appointment__c> appointments = [
                SELECT
                    Id,
                    Name,
                    Appointment_Date__c,
                    Appointment_Time__c,
                    Status__c,
                    Patient__c,
                    Doctor__c,
                    CreatedDate,
                    LastModifiedDate
                FROM Appointment__c
                WHERE Id = :appointmentId
                WITH USER_MODE
                LIMIT 1
            ];

            HospitalUtility.ensureRecordFound(
                appointments,
                'Appointment',
                appointmentId
            );

            return appointments[0];
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to retrieve appointment'
            );
        }
    }

    /**
     * Retrieves appointments for a specific patient.
     * @param patientId Salesforce Id of the patient record
     * @return List of Appointment__c records for the patient
     */
    public static List<Appointment__c> getAppointmentsByPatient(Id patientId) {
        try {
            HospitalUtility.validateRecordId(
                patientId,
                Patient__c.SObjectType,
                'Patient'
            );

            return [
                SELECT
                    Id,
                    Name,
                    Appointment_Date__c,
                    Appointment_Time__c,
                    Status__c,
                    Patient__c,
                    Doctor__c,
                    CreatedDate,
                    LastModifiedDate
                FROM Appointment__c
                WHERE Patient__c = :patientId
                WITH USER_MODE
                ORDER BY Appointment_Date__c ASC, Appointment_Time__c ASC
            ];
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to retrieve appointments by patient'
            );
        }
    }

    /**
     * Retrieves appointments for a specific doctor.
     * @param doctorId Salesforce Id of the doctor record
     * @return List of Appointment__c records for the doctor
     */
    public static List<Appointment__c> getAppointmentsByDoctor(Id doctorId) {
        try {
            HospitalUtility.validateRecordId(
                doctorId,
                Doctor__c.SObjectType,
                'Doctor'
            );

            return [
                SELECT
                    Id,
                    Name,
                    Appointment_Date__c,
                    Appointment_Time__c,
                    Status__c,
                    Patient__c,
                    Doctor__c,
                    CreatedDate,
                    LastModifiedDate
                FROM Appointment__c
                WHERE Doctor__c = :doctorId
                WITH USER_MODE
                ORDER BY Appointment_Date__c ASC, Appointment_Time__c ASC
            ];
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to retrieve appointments by doctor'
            );
        }
    }

    /**
     * Creates a new appointment record.
     * @param appointment Appointment__c record with field values (Id not required)
     * @return Newly created Appointment__c record
     */
    public static Appointment__c createAppointment(Appointment__c appointment) {
        try {
            validateAppointmentForSave(appointment, false);

            insert appointment;

            return getAppointmentById(appointment.Id);
        } catch (DmlException e) {
            throw HospitalUtility.buildDmlException(
                e,
                'Failed to create appointment'
            );
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to create appointment'
            );
        }
    }

    /**
     * Updates an existing appointment record.
     * @param appointment Appointment__c record including Id and fields to update
     * @return Updated Appointment__c record
     */
    public static Appointment__c updateAppointment(Appointment__c appointment) {
        try {
            validateAppointmentForSave(appointment, true);

            update appointment;

            return getAppointmentById(appointment.Id);
        } catch (DmlException e) {
            throw HospitalUtility.buildDmlException(
                e,
                'Failed to update appointment'
            );
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to update appointment'
            );
        }
    }

    /**
     * Deletes an appointment record by Id.
     * @param appointmentId Salesforce Id of the appointment to delete
     */
    public static void deleteAppointment(Id appointmentId) {
        try {
            HospitalUtility.validateRecordId(
                appointmentId,
                Appointment__c.SObjectType,
                'Appointment'
            );

            delete new Appointment__c(Id = appointmentId);
        } catch (DmlException e) {
            throw HospitalUtility.buildDmlException(
                e,
                'Failed to delete appointment'
            );
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to delete appointment'
            );
        }
    }

    /**
     * Validates appointment data before insert or update.
     * @param appointment Appointment record to validate
     * @param isUpdate True for update, false for insert
     */
    private static void validateAppointmentForSave(
        Appointment__c appointment,
        Boolean isUpdate
    ) {
        HospitalUtility.validateNotNull(appointment, 'Appointment');

        if (isUpdate) {
            HospitalUtility.validateUpdateId(appointment, 'Appointment');
        }

        HospitalUtility.validateRequiredId(appointment.Patient__c, 'Patient');
        HospitalUtility.validateRequiredId(appointment.Doctor__c, 'Doctor');
        HospitalUtility.validateRequiredDate(
            appointment.Appointment_Date__c,
            'Appointment Date'
        );
    }
}
