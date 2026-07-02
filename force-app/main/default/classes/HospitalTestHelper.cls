/**
 * Shared test helper for hospital management Apex tests.
 * Grants field-level access required by USER_MODE queries and DML operations.
 */
@IsTest
public class HospitalTestHelper {

    private static User privilegedUser;

    /**
     * Assigns hospital management permissions to the current test user.
     */
    public static void assignToRunningUser() {
        PermissionSet hospitalAccess = [
            SELECT Id
            FROM PermissionSet
            WHERE Name = 'Hospital_Management_Access'
            LIMIT 1
        ];

        List<PermissionSetAssignment> existingAssignments = [
            SELECT Id
            FROM PermissionSetAssignment
            WHERE AssigneeId = :UserInfo.getUserId()
            AND PermissionSetId = :hospitalAccess.Id
            LIMIT 1
        ];

        if (existingAssignments.isEmpty()) {
            insert new PermissionSetAssignment(
                AssigneeId = UserInfo.getUserId(),
                PermissionSetId = hospitalAccess.Id
            );
        }
    }

    /**
     * Returns a dedicated privileged user for tests that require System.runAs.
     * @return User with hospital management permissions
     */
    public static User getPrivilegedUser() {
        if (privilegedUser != null) {
            return privilegedUser;
        }

        Profile adminProfile = [
            SELECT Id
            FROM Profile
            WHERE Name = 'System Administrator'
            LIMIT 1
        ];

        privilegedUser = new User(
            Alias = 'hmtest',
            Email = 'hospital.test@example.com',
            EmailEncodingKey = 'UTF-8',
            FirstName = 'Hospital',
            LastName = 'Tester',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = adminProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            Username = 'hospital.tester.' + String.valueOf(Crypto.getRandomInteger()) + '@example.com'
        );
        insert privilegedUser;

        PermissionSet hospitalAccess = [
            SELECT Id
            FROM PermissionSet
            WHERE Name = 'Hospital_Management_Access'
            LIMIT 1
        ];

        insert new PermissionSetAssignment(
            AssigneeId = privilegedUser.Id,
            PermissionSetId = hospitalAccess.Id
        );

        return privilegedUser;
    }

    /**
     * Ensures hospital management permissions are available for tests.
     */
    public static void ensurePermissions() {
        assignToRunningUser();
    }
}
