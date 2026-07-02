import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const RECENT_LIMIT = 5;

function getDummyStore() {
    return (
        window.__HOSPITAL_MGMT_STORE__ || {
            patients: [],
            doctors: [],
            appointments: [],
            staff: [],
            counters: { patient: 1, doctor: 1, appointment: 1, staff: 1 }
        }
    );
}

function cloneList(list) {
    return (list || []).map((item) => ({ ...item }));
}

function showErrorToast(component, message, title = 'Error') {
    component.dispatchEvent(
        new ShowToastEvent({ title, message, variant: 'error' })
    );
}

export default class Dashboard extends LightningElement {
    patients = [];
    doctors = [];
    appointments = [];
    staffMembers = [];
    isLoading = true;

    patientMap = {};
    doctorMap = {};

    connectedCallback() {
        this.loadDashboardData();
    }

    loadDashboardData() {
        this.isLoading = true;
        try {
            const store = getDummyStore();
            this.patients = cloneList(store.patients);
            this.doctors = cloneList(store.doctors);
            this.appointments = cloneList(store.appointments);
            this.staffMembers = cloneList(store.staff);

            this.patientMap = this.patients.reduce((map, patient) => {
                map[patient.Id] = patient.Patient_Name__c;
                return map;
            }, {});

            this.doctorMap = this.doctors.reduce((map, doctor) => {
                map[doctor.Id] = doctor.Doctor_Name__c;
                return map;
            }, {});
        } catch (error) {
            showErrorToast(this, error.message, 'Failed to load dashboard');
        } finally {
            this.isLoading = false;
        }
    }

    get totalPatients() {
        return this.patients.length;
    }

    get totalDoctors() {
        return this.doctors.length;
    }

    get totalStaff() {
        return this.staffMembers.length;
    }

    get todaysAppointments() {
        const today = new Date().toISOString().split('T')[0];
        return this.appointments.filter(
            (appointment) => appointment.Appointment_Date__c === today
        ).length;
    }

    get recentAppointments() {
        return [...this.appointments]
            .slice(0, RECENT_LIMIT)
            .map((appointment) => ({
                id: appointment.Id,
                name: appointment.Name,
                date: appointment.Appointment_Date__c,
                time: this.formatTime(appointment.Appointment_Time__c),
                status: appointment.Status__c || '—',
                patient: this.patientMap[appointment.Patient__c] || '—',
                doctor: this.doctorMap[appointment.Doctor__c] || '—'
            }));
    }

    get recentPatients() {
        return [...this.patients]
            .slice(0, RECENT_LIMIT)
            .map((patient) => ({
                id: patient.Id,
                name: patient.Name,
                patientName: patient.Patient_Name__c,
                gender: patient.Gender__c || '—',
                phone: patient.Phone__c || '—',
                status: patient.Status__c || '—'
            }));
    }

    get hasRecentAppointments() {
        return this.recentAppointments.length > 0;
    }

    get hasRecentPatients() {
        return this.recentPatients.length > 0;
    }

    formatTime(timeValue) {
        if (!timeValue) {
            return '—';
        }

        if (typeof timeValue === 'object' && timeValue.hour !== undefined) {
            const hours = String(timeValue.hour).padStart(2, '0');
            const minutes = String(timeValue.minute).padStart(2, '0');
            return `${hours}:${minutes}`;
        }

        return String(timeValue);
    }
}
