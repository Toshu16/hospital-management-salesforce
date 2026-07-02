import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import LightningConfirm from 'lightning/confirm';

const ROW_ACTIONS = [
    { label: 'View', name: 'view' },
    { label: 'Edit', name: 'edit' },
    { label: 'Delete', name: 'delete' }
];

const STATUS_OPTIONS = [
    { label: 'All Statuses', value: '' },
    { label: 'Scheduled', value: 'Scheduled' },
    { label: 'Completed', value: 'Completed' },
    { label: 'Cancelled', value: 'Cancelled' }
];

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

function showSuccessToast(component, message) {
    component.dispatchEvent(
        new ShowToastEvent({ title: 'Success', message, variant: 'success' })
    );
}

function showErrorToast(component, message, title = 'Error') {
    component.dispatchEvent(
        new ShowToastEvent({ title, message, variant: 'error' })
    );
}

export default class AppointmentList extends LightningElement {
    columns = [
        { label: 'Appointment ID', fieldName: 'Name', type: 'text' },
        { label: 'Date', fieldName: 'Appointment_Date__c', type: 'date-local' },
        { label: 'Time', fieldName: 'displayTime', type: 'text' },
        { label: 'Status', fieldName: 'Status__c', type: 'text' },
        { label: 'Patient', fieldName: 'patientName', type: 'text' },
        { label: 'Doctor', fieldName: 'doctorName', type: 'text' },
        { type: 'action', typeAttributes: { rowActions: { fieldName: 'actions' } } }
    ];

    statusOptions = STATUS_OPTIONS;

    appointments = [];
    filteredAppointments = [];
    patientMap = {};
    doctorMap = {};
    searchKey = '';
    statusFilter = '';
    isLoading = true;
    isDeleting = false;

    _refreshToken = 0;

    connectedCallback() {
        this.loadAppointments();
    }

    @api
    get refreshToken() {
        return this._refreshToken;
    }

    set refreshToken(value) {
        this._refreshToken = value;
        this.loadAppointments();
    }

    loadAppointments() {
        this.isLoading = true;
        try {
            const store = getDummyStore();
            const patients = cloneList(store.patients);
            const doctors = cloneList(store.doctors);

            this.patientMap = patients.reduce((map, patient) => {
                map[patient.Id] = patient.Patient_Name__c;
                return map;
            }, {});

            this.doctorMap = doctors.reduce((map, doctor) => {
                map[doctor.Id] = doctor.Doctor_Name__c;
                return map;
            }, {});

            this.appointments = cloneList(store.appointments);
            this.buildDisplayData();
        } catch (error) {
            showErrorToast(this, error.message, 'Failed to load appointments');
        } finally {
            this.isLoading = false;
        }
    }

    get hasAppointments() {
        return this.filteredAppointments.length > 0;
    }

    buildDisplayData() {
        this.appointments = this.appointments.map((appointment) => ({
            ...appointment,
            displayTime: this.formatTime(appointment.Appointment_Time__c),
            patientName: this.patientMap[appointment.Patient__c] || '—',
            doctorName: this.doctorMap[appointment.Doctor__c] || '—',
            actions: ROW_ACTIONS
        }));

        this.applyFilters();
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

    handleSearchChange(event) {
        this.searchKey = event.target.value;
        this.applyFilters();
    }

    handleStatusChange(event) {
        this.statusFilter = event.detail.value;
        this.applyFilters();
    }

    applyFilters() {
        const search = this.searchKey.trim().toLowerCase();

        this.filteredAppointments = this.appointments.filter((appointment) => {
            const matchesSearch =
                !search ||
                (appointment.Name && appointment.Name.toLowerCase().includes(search)) ||
                (appointment.patientName &&
                    appointment.patientName.toLowerCase().includes(search)) ||
                (appointment.doctorName &&
                    appointment.doctorName.toLowerCase().includes(search));

            const matchesStatus =
                !this.statusFilter || appointment.Status__c === this.statusFilter;

            return matchesSearch && matchesStatus;
        });
    }

    handleAdd() {
        this.dispatchEvent(new CustomEvent('add'));
    }

    async handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;

        if (actionName === 'view' || actionName === 'edit') {
            this.dispatchEvent(
                new CustomEvent(actionName, {
                    detail: row.Id
                })
            );
            return;
        }

        if (actionName === 'delete') {
            const confirmed = await LightningConfirm.open({
                message: `Delete appointment "${row.Name}"?`,
                label: 'Confirm Delete',
                theme: 'warning'
            });

            if (!confirmed) {
                return;
            }

            this.isDeleting = true;
            try {
                const store = getDummyStore();
                store.appointments = store.appointments.filter(
                    (appointment) => appointment.Id !== row.Id
                );
                showSuccessToast(this, 'Appointment deleted successfully.');
                this.loadAppointments();
            } catch (error) {
                showErrorToast(this, error.message, 'Delete failed');
            } finally {
                this.isDeleting = false;
            }
        }
    }
}
