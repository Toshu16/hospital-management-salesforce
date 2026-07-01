/**
 * Utility class for shared hospital management logic.
 * Provides reusable validation, exception handling, and helper methods.
 */
public with sharing class HospitalUtility {

    /**
     * Validates that a record Id is provided and matches the expected SObject type.
     * @param recordId Salesforce Id to validate
     * @param expectedType Expected SObject type for the Id
     * @param objectLabel User-friendly object label for error messages
     */
    public static void validateRecordId(
        Id recordId,
        Schema.SObjectType expectedType,
        String objectLabel
    ) {
        if (recordId == null) {
            throw new AuraHandledException(objectLabel + ' Id is required.');
        }

        if (recordId.getSObjectType() != expectedType) {
            throw new AuraHandledException(
                'Invalid ' + objectLabel + ' Id provided.'
            );
        }
    }

    /**
     * Validates that an SObject record is not null.
     * @param record SObject record to validate
     * @param objectLabel User-friendly object label for error messages
     */
    public static void validateNotNull(SObject record, String objectLabel) {
        if (record == null) {
            throw new AuraHandledException(objectLabel + ' data is required.');
        }
    }

    /**
     * Validates that a record Id is present for update operations.
     * @param record SObject record to validate
     * @param objectLabel User-friendly object label for error messages
     */
    public static void validateUpdateId(SObject record, String objectLabel) {
        if (record.Id == null) {
            throw new AuraHandledException(
                objectLabel + ' Id is required for update.'
            );
        }
    }

    /**
     * Validates that a required text field is not blank.
     * @param fieldValue Field value to validate
     * @param fieldLabel User-friendly field label for error messages
     */
    public static void validateRequiredString(
        String fieldValue,
        String fieldLabel
    ) {
        if (String.isBlank(fieldValue)) {
            throw new AuraHandledException(fieldLabel + ' is required.');
        }
    }

    /**
     * Validates that a required lookup or Id field is not null.
     * @param fieldValue Field value to validate
     * @param fieldLabel User-friendly field label for error messages
     */
    public static void validateRequiredId(Id fieldValue, String fieldLabel) {
        if (fieldValue == null) {
            throw new AuraHandledException(fieldLabel + ' is required.');
        }
    }

    /**
     * Validates that a required date field is not null.
     * @param fieldValue Field value to validate
     * @param fieldLabel User-friendly field label for error messages
     */
    public static void validateRequiredDate(Date fieldValue, String fieldLabel) {
        if (fieldValue == null) {
            throw new AuraHandledException(fieldLabel + ' is required.');
        }
    }

    /**
     * Ensures a SOQL query returned at least one record.
     * @param records Query results to validate
     * @param objectLabel User-friendly object label for error messages
     * @param recordId Record Id used in the query
     */
    public static void ensureRecordFound(
        List<SObject> records,
        String objectLabel,
        Id recordId
    ) {
        if (records == null || records.isEmpty()) {
            throw new AuraHandledException(
                objectLabel + ' not found with Id: ' + recordId
            );
        }
    }

    /**
     * Builds an AuraHandledException from a DML exception.
     * @param e DML exception thrown during DML operation
     * @param operationMessage Context message for the failed operation
     * @return AuraHandledException with a meaningful message
     */
    public static AuraHandledException buildDmlException(
        DmlException e,
        String operationMessage
    ) {
        return new AuraHandledException(
            operationMessage + ': ' + e.getDmlMessage(0)
        );
    }

    /**
     * Builds an AuraHandledException from a generic exception.
     * @param e Exception thrown during processing
     * @param operationMessage Context message for the failed operation
     * @return AuraHandledException with a meaningful message
     */
    public static AuraHandledException buildException(
        Exception e,
        String operationMessage
    ) {
        return new AuraHandledException(
            operationMessage + ': ' + e.getMessage()
        );
    }

    /**
     * Generates a valid-format Id for an SObject type that does not exist.
     * @param objectType SObject type used to derive the key prefix
     * @return Fake Salesforce Id
     */
    public static Id generateFakeId(Schema.SObjectType objectType) {
        String keyPrefix = objectType.getDescribe().getKeyPrefix();
        return (Id) (keyPrefix + '0'.repeat(12));
    }

    /**
     * Executes a dynamic SOQL query and returns the results.
     * @param soqlQuery SOQL query string to execute
     * @return List of SObject records from the query
     */
    public static List<SObject> queryRecords(String soqlQuery) {
        return Database.query(soqlQuery);
    }
}
