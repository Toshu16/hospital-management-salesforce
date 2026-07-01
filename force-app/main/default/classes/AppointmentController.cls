/**
 * Controller for Appointment__c CRUD operations.
 * Exposes @AuraEnabled methods for Lightning Web Components.
 */
public with sharing class AppointmentController {

    /**
     * Retrieves all appointment records ordered by date and time.
     * @return List of Appointment__c records
     */
    @AuraEnabled(cacheable=true)
    public static List<Appointment__c> getAppointments() {
        return AppointmentService.getAppointments();
    }

    /**
     * Retrieves a single appointment by Salesforce Id.
     * @param appointmentId Salesforce Id of the appointment record
     * @return Appointment__c record
     */
    @AuraEnabled(cacheable=true)
    public static Appointment__c getAppointmentById(Id appointmentId) {
        return AppointmentService.getAppointmentById(appointmentId);
    }

    /**
     * Retrieves appointments for a specific patient.
     * @param patientId Salesforce Id of the patient record
     * @return List of Appointment__c records for the patient
     */
    @AuraEnabled(cacheable=true)
    public static List<Appointment__c> getAppointmentsByPatient(Id patientId) {
        return AppointmentService.getAppointmentsByPatient(patientId);
    }

    /**
     * Retrieves appointments for a specific doctor.
     * @param doctorId Salesforce Id of the doctor record
     * @return List of Appointment__c records for the doctor
     */
    @AuraEnabled(cacheable=true)
    public static List<Appointment__c> getAppointmentsByDoctor(Id doctorId) {
        return AppointmentService.getAppointmentsByDoctor(doctorId);
    }

    /**
     * Creates a new appointment record.
     * @param appointment Appointment__c record with field values (Id not required)
     * @return Newly created Appointment__c record
     */
    @AuraEnabled
    public static Appointment__c createAppointment(Appointment__c appointment) {
        return AppointmentService.createAppointment(appointment);
    }

    /**
     * Updates an existing appointment record.
     * @param appointment Appointment__c record including Id and fields to update
     * @return Updated Appointment__c record
     */
    @AuraEnabled
    public static Appointment__c updateAppointment(Appointment__c appointment) {
        return AppointmentService.updateAppointment(appointment);
    }

    /**
     * Deletes an appointment record by Id.
     * @param appointmentId Salesforce Id of the appointment to delete
     */
    @AuraEnabled
    public static void deleteAppointment(Id appointmentId) {
        AppointmentService.deleteAppointment(appointmentId);
    }
}
