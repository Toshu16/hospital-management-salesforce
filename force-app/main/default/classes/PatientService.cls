/**
 * Service layer for Patient__c business logic and data access.
 */
public with sharing class PatientService {

    private static final String PATIENT_FIELDS =
        'Id, Name, Patient_Name__c, Gender__c, DOB__c, ' +
        'Phone__c, Email__c, Address__c, Appointment__c, Blood_Group__c, ' +
        'Disease__c, Status__c, CreatedDate, LastModifiedDate';

    /**
     * Retrieves all patient records ordered by name.
     * @return List of Patient__c records
     */
    public static List<Patient__c> getPatients() {
        try {
            String query =
                'SELECT ' + PATIENT_FIELDS + ' FROM Patient__c ORDER BY Patient_Name__c ASC';
            return (List<Patient__c>) HospitalUtility.queryRecords(query);
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to retrieve patients'
            );
        }
    }

    /**
     * Retrieves a single patient by Salesforce Id.
     * @param patientId Salesforce Id of the patient record
     * @return Patient__c record
     */
    public static Patient__c getPatientById(Id patientId) {
        try {
            HospitalUtility.validateRecordId(
                patientId,
                Patient__c.SObjectType,
                'Patient'
            );

            List<Patient__c> patients = [
                SELECT
                    Id,
                    Name,
                    Patient_Name__c,
                    Gender__c,
                    DOB__c,
                    Phone__c,
                    Email__c,
                    Address__c,
                    Appointment__c,
                    Blood_Group__c,
                    Disease__c,
                    Status__c,
                    CreatedDate,
                    LastModifiedDate
                FROM Patient__c
                WHERE Id = :patientId
                WITH USER_MODE
                LIMIT 1
            ];

            HospitalUtility.ensureRecordFound(patients, 'Patient', patientId);

            return patients[0];
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to retrieve patient'
            );
        }
    }

    /**
     * Creates a new patient record.
     * @param patient Patient__c record with field values (Id not required)
     * @return Newly created Patient__c record
     */
    public static Patient__c createPatient(Patient__c patient) {
        try {
            validatePatientForSave(patient, false);

            insert patient;

            return getPatientById(patient.Id);
        } catch (DmlException e) {
            throw HospitalUtility.buildDmlException(e, 'Failed to create patient');
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(e, 'Failed to create patient');
        }
    }

    /**
     * Updates an existing patient record.
     * @param patient Patient__c record including Id and fields to update
     * @return Updated Patient__c record
     */
    public static Patient__c updatePatient(Patient__c patient) {
        try {
            validatePatientForSave(patient, true);

            update patient;

            return getPatientById(patient.Id);
        } catch (DmlException e) {
            throw HospitalUtility.buildDmlException(e, 'Failed to update patient');
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(e, 'Failed to update patient');
        }
    }

    /**
     * Deletes a patient record by Id.
     * @param patientId Salesforce Id of the patient to delete
     */
    public static void deletePatient(Id patientId) {
        try {
            HospitalUtility.validateRecordId(
                patientId,
                Patient__c.SObjectType,
                'Patient'
            );

            delete new Patient__c(Id = patientId);
        } catch (DmlException e) {
            throw HospitalUtility.buildDmlException(e, 'Failed to delete patient');
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(e, 'Failed to delete patient');
        }
    }

    /**
     * Validates patient data before insert or update.
     * @param patient Patient record to validate
     * @param isUpdate True for update, false for insert
     */
    private static void validatePatientForSave(
        Patient__c patient,
        Boolean isUpdate
    ) {
        HospitalUtility.validateNotNull(patient, 'Patient');

        if (isUpdate) {
            HospitalUtility.validateUpdateId(patient, 'Patient');
        }

        HospitalUtility.validateRequiredString(
            patient.Patient_Name__c,
            'Patient Name'
        );
    }
}
