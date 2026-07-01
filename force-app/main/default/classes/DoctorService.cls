/**
 * Service layer for Doctor__c business logic and data access.
 */
public with sharing class DoctorService {

    private static final String DOCTOR_FIELDS =
        'Id, Name, Doctor_Name__c, Specialization__c, Experience__c, ' +
        'Phone__c, Email__c, Appointment__c, CreatedDate, LastModifiedDate';

    /**
     * Retrieves all doctor records ordered by name.
     * @return List of Doctor__c records
     */
    public static List<Doctor__c> getDoctors() {
        try {
            String query =
                'SELECT ' + DOCTOR_FIELDS + ' FROM Doctor__c ORDER BY Doctor_Name__c ASC';
            return (List<Doctor__c>) HospitalUtility.queryRecords(query);
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to retrieve doctors'
            );
        }
    }

    /**
     * Retrieves a single doctor by Salesforce Id.
     * @param doctorId Salesforce Id of the doctor record
     * @return Doctor__c record
     */
    public static Doctor__c getDoctorById(Id doctorId) {
        try {
            HospitalUtility.validateRecordId(
                doctorId,
                Doctor__c.SObjectType,
                'Doctor'
            );

            List<Doctor__c> doctors = [
                SELECT
                    Id,
                    Name,
                    Doctor_Name__c,
                    Specialization__c,
                    Experience__c,
                    Phone__c,
                    Email__c,
                    Appointment__c,
                    CreatedDate,
                    LastModifiedDate
                FROM Doctor__c
                WHERE Id = :doctorId
                WITH USER_MODE
                LIMIT 1
            ];

            HospitalUtility.ensureRecordFound(doctors, 'Doctor', doctorId);

            return doctors[0];
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to retrieve doctor'
            );
        }
    }

    /**
     * Creates a new doctor record.
     * @param doctor Doctor__c record with field values (Id not required)
     * @return Newly created Doctor__c record
     */
    public static Doctor__c createDoctor(Doctor__c doctor) {
        try {
            validateDoctorForSave(doctor, false);

            insert doctor;

            return getDoctorById(doctor.Id);
        } catch (DmlException e) {
            throw HospitalUtility.buildDmlException(e, 'Failed to create doctor');
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(e, 'Failed to create doctor');
        }
    }

    /**
     * Updates an existing doctor record.
     * @param doctor Doctor__c record including Id and fields to update
     * @return Updated Doctor__c record
     */
    public static Doctor__c updateDoctor(Doctor__c doctor) {
        try {
            validateDoctorForSave(doctor, true);

            update doctor;

            return getDoctorById(doctor.Id);
        } catch (DmlException e) {
            throw HospitalUtility.buildDmlException(e, 'Failed to update doctor');
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(e, 'Failed to update doctor');
        }
    }

    /**
     * Deletes a doctor record by Id.
     * @param doctorId Salesforce Id of the doctor to delete
     */
    public static void deleteDoctor(Id doctorId) {
        try {
            HospitalUtility.validateRecordId(
                doctorId,
                Doctor__c.SObjectType,
                'Doctor'
            );

            delete new Doctor__c(Id = doctorId);
        } catch (DmlException e) {
            throw HospitalUtility.buildDmlException(e, 'Failed to delete doctor');
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(e, 'Failed to delete doctor');
        }
    }

    /**
     * Validates doctor data before insert or update.
     * @param doctor Doctor record to validate
     * @param isUpdate True for update, false for insert
     */
    private static void validateDoctorForSave(
        Doctor__c doctor,
        Boolean isUpdate
    ) {
        HospitalUtility.validateNotNull(doctor, 'Doctor');

        if (isUpdate) {
            HospitalUtility.validateUpdateId(doctor, 'Doctor');
        }

        HospitalUtility.validateRequiredString(
            doctor.Doctor_Name__c,
            'Doctor Name'
        );
    }
}
