import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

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

export default class DoctorForm extends LightningElement {
    @api recordId;
    @api viewMode = false;

    appointmentOptions = [{ label: '-- None --', value: '' }];

    doctorName = '';
    specialization = '';
    experience = '';
    phone = '';
    email = '';
    appointmentId = '';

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
            const appointments = cloneList(store.appointments);
            this.appointmentOptions = [
                { label: '-- None --', value: '' },
                ...appointments.map((appointment) => ({
                    label: appointment.Name,
                    value: appointment.Id
                }))
            ];

            if (this.recordId) {
                const doctor = store.doctors.find(
                    (item) => item.Id === this.recordId
                );
                if (!doctor) {
                    throw new Error('Doctor not found.');
                }
                this.populateForm(doctor);
            }
        } catch (error) {
            showErrorToast(this, error.message, 'Failed to load doctor form');
        } finally {
            this.formLoaded = true;
            this.isLoading = false;
        }
    }

    get formTitle() {
        if (this.viewMode) {
            return 'View Doctor';
        }
        return this.recordId ? 'Edit Doctor' : 'Doctor Registration';
    }

    get isReadOnly() {
        return this.viewMode;
    }

    get isSubmitDisabled() {
        return this.isReadOnly || this.isSaving;
    }

    populateForm(doctor) {
        this.doctorName = doctor.Doctor_Name__c || '';
        this.specialization = doctor.Specialization__c || '';
        this.experience = doctor.Experience__c ?? '';
        this.phone = doctor.Phone__c || '';
        this.email = doctor.Email__c || '';
        this.appointmentId = doctor.Appointment__c || '';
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
                const doctor = store.doctors.find(
                    (item) => item.Id === this.recordId
                );
                if (doctor) {
                    this.populateForm(doctor);
                }
            } catch (error) {
                showErrorToast(this, error.message, 'Failed to reset form');
            } finally {
                this.isLoading = false;
            }
            return;
        }

        this.doctorName = '';
        this.specialization = '';
        this.experience = '';
        this.phone = '';
        this.email = '';
        this.appointmentId = '';
    }

    handleSave() {
        if (this.isReadOnly) {
            return;
        }

        const doctor = {
            Doctor_Name__c: this.doctorName,
            Specialization__c: this.specialization,
            Experience__c: this.experience ? Number(this.experience) : null,
            Phone__c: this.phone,
            Email__c: this.email,
            Appointment__c: this.appointmentId || ''
        };

        this.isSaving = true;
        try {
            const store = getDummyStore();

            if (this.recordId) {
                const index = store.doctors.findIndex(
                    (item) => item.Id === this.recordId
                );
                if (index === -1) {
                    throw new Error('Doctor not found.');
                }
                store.doctors[index] = {
                    ...store.doctors[index],
                    ...doctor,
                    Id: this.recordId
                };
                showSuccessToast(this, 'Doctor updated successfully.');
            } else {
                const counter = store.counters.doctor;
                const newDoctor = {
                    ...doctor,
                    Id: `doc-${String(counter).padStart(3, '0')}`,
                    Name: `DOC-${String(counter).padStart(3, '0')}`
                };
                store.counters.doctor += 1;
                store.doctors.push(newDoctor);
                showSuccessToast(this, 'Doctor created successfully.');
            }

            this.dispatchEvent(new CustomEvent('saved'));
        } catch (error) {
            showErrorToast(this, error.message, 'Save failed');
        } finally {
            this.isSaving = false;
        }
    }
}
