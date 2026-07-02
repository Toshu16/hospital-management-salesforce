import { LightningElement } from 'lwc';

const SIDEBAR_MENU_MAP = {
    patientForm: 'patients',
    doctorForm: 'doctors',
    appointmentForm: 'appointments',
    staffForm: 'staff'
};

const INITIAL_DUMMY_DATA = (() => {
    const today = new Date().toISOString().split('T')[0];
    return {
        patients: [
            {
                Id: 'pat-001',
                Name: 'PAT-001',
                Patient_Name__c: 'John Doe',
                Gender__c: 'Male',
                DOB__c: '1990-05-15',
                Phone__c: '5550100100',
                Email__c: 'john.doe@example.com',
                Address__c: '123 Main St',
                Blood_Group__c: 'O+',
                Disease__c: 'Hypertension',
                Status__c: 'Registered',
                Appointment__c: 'apt-001'
            },
            {
                Id: 'pat-002',
                Name: 'PAT-002',
                Patient_Name__c: 'Jane Smith',
                Gender__c: 'Female',
                DOB__c: '1985-08-22',
                Phone__c: '5550100101',
                Email__c: 'jane.smith@example.com',
                Address__c: '456 Oak Ave',
                Blood_Group__c: 'A+',
                Disease__c: 'Diabetes',
                Status__c: 'Scheduled',
                Appointment__c: 'apt-002'
            }
        ],
        doctors: [
            {
                Id: 'doc-001',
                Name: 'DOC-001',
                Doctor_Name__c: 'Dr. Sarah Smith',
                Specialization__c: 'Cardiology',
                Experience__c: 10,
                Phone__c: '5550100200',
                Email__c: 'sarah.smith@hospital.com',
                Appointment__c: 'apt-001'
            },
            {
                Id: 'doc-002',
                Name: 'DOC-002',
                Doctor_Name__c: 'Dr. Michael Brown',
                Specialization__c: 'Neurology',
                Experience__c: 15,
                Phone__c: '5550100201',
                Email__c: 'michael.brown@hospital.com',
                Appointment__c: 'apt-002'
            }
        ],
        appointments: [
            {
                Id: 'apt-001',
                Name: 'APT-001',
                Appointment_Date__c: today,
                Appointment_Time__c: '10:30',
                Status__c: 'Scheduled',
                Patient__c: 'pat-001',
                Doctor__c: 'doc-001'
            },
            {
                Id: 'apt-002',
                Name: 'APT-002',
                Appointment_Date__c: '2026-07-10',
                Appointment_Time__c: '14:00',
                Status__c: 'Scheduled',
                Patient__c: 'pat-002',
                Doctor__c: 'doc-002'
            }
        ],
        staff: [
            {
                Id: 'stf-001',
                Name: 'STF-001',
                Staff_Name__c: 'Jane Nurse',
                Role__c: 'Nurse',
                Department__c: 'Emergency',
                Phone__c: '5550100300'
            },
            {
                Id: 'stf-002',
                Name: 'STF-002',
                Staff_Name__c: 'Robert Admin',
                Role__c: 'Administrator',
                Department__c: 'Administration',
                Phone__c: '5550100301'
            }
        ],
        counters: { patient: 3, doctor: 3, appointment: 3, staff: 3 }
    };
})();

export default class HospitalDashboard extends LightningElement {
    currentPage = 'dashboard';

    selectedPatientId = null;
    selectedDoctorId = null;
    selectedAppointmentId = null;
    selectedStaffId = null;

    patientViewMode = false;
    doctorViewMode = false;
    appointmentViewMode = false;
    staffViewMode = false;

    patientRefreshToken = 0;
    doctorRefreshToken = 0;
    appointmentRefreshToken = 0;
    staffRefreshToken = 0;

    connectedCallback() {
        if (!window.__HOSPITAL_MGMT_STORE__) {
            window.__HOSPITAL_MGMT_STORE__ = JSON.parse(
                JSON.stringify(INITIAL_DUMMY_DATA)
            );
        }
    }

    get activeSidebarMenu() {
        return SIDEBAR_MENU_MAP[this.currentPage] || this.currentPage;
    }

    get isDashboard() {
        return this.currentPage === 'dashboard';
    }

    get isPatients() {
        return this.currentPage === 'patients';
    }

    get isPatientForm() {
        return this.currentPage === 'patientForm';
    }

    get isDoctors() {
        return this.currentPage === 'doctors';
    }

    get isDoctorForm() {
        return this.currentPage === 'doctorForm';
    }

    get isAppointments() {
        return this.currentPage === 'appointments';
    }

    get isAppointmentForm() {
        return this.currentPage === 'appointmentForm';
    }

    get isStaff() {
        return this.currentPage === 'staff';
    }

    get isStaffForm() {
        return this.currentPage === 'staffForm';
    }

    handleNavigation(event) {
        if (typeof event.detail === 'string') {
            this.resetFormState();
            this.currentPage = event.detail;
        }
    }

    handleLogout() {
        // Placeholder for logout action.
    }

    resetFormState() {
        this.selectedPatientId = null;
        this.selectedDoctorId = null;
        this.selectedAppointmentId = null;
        this.selectedStaffId = null;
        this.patientViewMode = false;
        this.doctorViewMode = false;
        this.appointmentViewMode = false;
        this.staffViewMode = false;
    }

    handleAddPatient() {
        this.selectedPatientId = null;
        this.patientViewMode = false;
        this.currentPage = 'patientForm';
    }

    handleViewPatient(event) {
        this.selectedPatientId = event.detail;
        this.patientViewMode = true;
        this.currentPage = 'patientForm';
    }

    handleEditPatient(event) {
        this.selectedPatientId = event.detail;
        this.patientViewMode = false;
        this.currentPage = 'patientForm';
    }

    handlePatientSaved() {
        this.patientRefreshToken += 1;
        this.selectedPatientId = null;
        this.patientViewMode = false;
        this.currentPage = 'patients';
    }

    handlePatientCancel() {
        this.selectedPatientId = null;
        this.patientViewMode = false;
        this.currentPage = 'patients';
    }

    handleAddDoctor() {
        this.selectedDoctorId = null;
        this.doctorViewMode = false;
        this.currentPage = 'doctorForm';
    }

    handleViewDoctor(event) {
        this.selectedDoctorId = event.detail;
        this.doctorViewMode = true;
        this.currentPage = 'doctorForm';
    }

    handleEditDoctor(event) {
        this.selectedDoctorId = event.detail;
        this.doctorViewMode = false;
        this.currentPage = 'doctorForm';
    }

    handleDoctorSaved() {
        this.doctorRefreshToken += 1;
        this.selectedDoctorId = null;
        this.doctorViewMode = false;
        this.currentPage = 'doctors';
    }

    handleDoctorCancel() {
        this.selectedDoctorId = null;
        this.doctorViewMode = false;
        this.currentPage = 'doctors';
    }

    handleAddAppointment() {
        this.selectedAppointmentId = null;
        this.appointmentViewMode = false;
        this.currentPage = 'appointmentForm';
    }

    handleViewAppointment(event) {
        this.selectedAppointmentId = event.detail;
        this.appointmentViewMode = true;
        this.currentPage = 'appointmentForm';
    }

    handleEditAppointment(event) {
        this.selectedAppointmentId = event.detail;
        this.appointmentViewMode = false;
        this.currentPage = 'appointmentForm';
    }

    handleAppointmentSaved() {
        this.appointmentRefreshToken += 1;
        this.selectedAppointmentId = null;
        this.appointmentViewMode = false;
        this.currentPage = 'appointments';
    }

    handleAppointmentCancel() {
        this.selectedAppointmentId = null;
        this.appointmentViewMode = false;
        this.currentPage = 'appointments';
    }

    handleAddStaff() {
        this.selectedStaffId = null;
        this.staffViewMode = false;
        this.currentPage = 'staffForm';
    }

    handleViewStaff(event) {
        this.selectedStaffId = event.detail;
        this.staffViewMode = true;
        this.currentPage = 'staffForm';
    }

    handleEditStaff(event) {
        this.selectedStaffId = event.detail;
        this.staffViewMode = false;
        this.currentPage = 'staffForm';
    }

    handleStaffSaved() {
        this.staffRefreshToken += 1;
        this.selectedStaffId = null;
        this.staffViewMode = false;
        this.currentPage = 'staff';
    }

    handleStaffCancel() {
        this.selectedStaffId = null;
        this.staffViewMode = false;
        this.currentPage = 'staff';
    }
}
