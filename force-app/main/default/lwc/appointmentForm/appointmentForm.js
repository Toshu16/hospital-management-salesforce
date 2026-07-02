import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const STATUS_OPTIONS = [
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

export default class AppointmentForm extends LightningElement {
    @api recordId;
    @api viewMode = false;

    statusOptions = STATUS_OPTIONS;
    patientOptions = [];
    doctorOptions = [];

    appointmentDate = '';
    appointmentTime = '';
    status = 'Scheduled';
    patientId = '';
    doctorId = '';

    isLoading = false;
    isSaving = false;
    formLoaded = false;

    connectedCallback() {
        this.loadFormData();
    }

    loadFormData() {
        this.isLoading = true;
        try {
            const store = getDummyStore();
            const patients = cloneList(store.patients);
            const doctors = cloneList(store.doctors);

            this.patientOptions = patients.map((patient) => ({
                label: patient.Patient_Name__c,
                value: patient.Id
            }));

            this.doctorOptions = doctors.map((doctor) => ({
                label: doctor.Doctor_Name__c,
                value: doctor.Id
            }));

            if (this.recordId) {
                const appointment = store.appointments.find(
                    (item) => item.Id === this.recordId
                );
                if (!appointment) {
                    throw new Error('Appointment not found.');
                }
                this.populateForm(appointment);
            }
        } catch (error) {
            showErrorToast(this, error.message, 'Failed to load appointment form');
        } finally {
            this.formLoaded = true;
            this.isLoading = false;
        }
    }

    get formTitle() {
        if (this.viewMode) {
            return 'View Appointment';
        }
        return this.recordId ? 'Edit Appointment' : 'Appointment Form';
    }

    get isReadOnly() {
        return this.viewMode;
    }

    get isSubmitDisabled() {
        return this.isReadOnly || this.isSaving;
    }

    populateForm(appointment) {
        this.appointmentDate = appointment.Appointment_Date__c || '';
        this.appointmentTime = appointment.Appointment_Time__c || '';
        this.status = appointment.Status__c || 'Scheduled';
        this.patientId = appointment.Patient__c || '';
        this.doctorId = appointment.Doctor__c || '';
    }

    handleInputChange(event) {
        const field = event.target.dataset.field;
        this[field] =
            event.detail && event.detail.value !== undefined
                ? event.detail.value
                : event.target.value;
    }

    handleCancel() {
        this.dispatchEvent(new CustomEvent('cancel'));
    }

    handleReset() {
        if (this.recordId) {
            this.isLoading = true;
            try {
                const store = getDummyStore();
                const appointment = store.appointments.find(
                    (item) => item.Id === this.recordId
                );
                if (appointment) {
                    this.populateForm(appointment);
                }
            } catch (error) {
                showErrorToast(this, error.message, 'Failed to reset form');
            } finally {
                this.isLoading = false;
            }
            return;
        }

        this.appointmentDate = '';
        this.appointmentTime = '';
        this.status = 'Scheduled';
        this.patientId = '';
        this.doctorId = '';
    }

    handleSave() {
        if (this.isReadOnly) {
            return;
        }

        const appointment = {
            Appointment_Date__c: this.appointmentDate,
            Appointment_Time__c: this.appointmentTime,
            Status__c: this.status,
            Patient__c: this.patientId,
            Doctor__c: this.doctorId
        };

        this.isSaving = true;
        try {
            const store = getDummyStore();

            if (this.recordId) {
                const index = store.appointments.findIndex(
                    (item) => item.Id === this.recordId
                );
                if (index === -1) {
                    throw new Error('Appointment not found.');
                }
                store.appointments[index] = {
                    ...store.appointments[index],
                    ...appointment,
                    Id: this.recordId
                };
                showSuccessToast(this, 'Appointment updated successfully.');
            } else {
                const counter = store.counters.appointment;
                const newAppointment = {
                    ...appointment,
                    Id: `apt-${String(counter).padStart(3, '0')}`,
                    Name: `APT-${String(counter).padStart(3, '0')}`
                };
                store.counters.appointment += 1;
                store.appointments.push(newAppointment);
                showSuccessToast(this, 'Appointment created successfully.');
            }

            this.dispatchEvent(new CustomEvent('saved'));
        } catch (error) {
            showErrorToast(this, error.message, 'Save failed');
        } finally {
            this.isSaving = false;
        }
    }
}
