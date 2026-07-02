import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const GENDER_OPTIONS = [
    { label: 'Male', value: 'Male' },
    { label: 'Female', value: 'Female' },
    { label: 'Other', value: 'Other' }
];

const BLOOD_GROUP_OPTIONS = [
    { label: 'A+', value: 'A+' },
    { label: 'A-', value: 'A-' },
    { label: 'B+', value: 'B+' },
    { label: 'B-', value: 'B-' },
    { label: 'AB+', value: 'AB+' },
    { label: 'AB-', value: 'AB-' },
    { label: 'O+', value: 'O+' },
    { label: 'O-', value: 'O-' }
];

const STATUS_OPTIONS = [
    { label: 'Registered', value: 'Registered' },
    { label: 'Scheduled', value: 'Scheduled' },
    { label: 'Critical', value: 'Critical' }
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

export default class PatientForm extends LightningElement {
    @api recordId;
    @api viewMode = false;

    genderOptions = GENDER_OPTIONS;
    bloodGroupOptions = BLOOD_GROUP_OPTIONS;
    statusOptions = STATUS_OPTIONS;
    appointmentOptions = [{ label: '-- None --', value: '' }];

    patientName = '';
    gender = '';
    dob = '';
    phone = '';
    email = '';
    address = '';
    bloodGroup = '';
    disease = '';
    status = 'Registered';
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
                const patient = store.patients.find(
                    (item) => item.Id === this.recordId
                );
                if (!patient) {
                    throw new Error('Patient not found.');
                }
                this.populateForm(patient);
            }
        } catch (error) {
            showErrorToast(this, error.message, 'Failed to load patient form');
        } finally {
            this.formLoaded = true;
            this.isLoading = false;
        }
    }

    get formTitle() {
        if (this.viewMode) {
            return 'View Patient';
        }
        return this.recordId ? 'Edit Patient' : 'Patient Registration';
    }

    get isReadOnly() {
        return this.viewMode;
    }

    get isSubmitDisabled() {
        return this.isReadOnly || this.isSaving;
    }

    populateForm(patient) {
        this.patientName = patient.Patient_Name__c || '';
        this.gender = patient.Gender__c || '';
        this.dob = patient.DOB__c || '';
        this.phone = patient.Phone__c || '';
        this.email = patient.Email__c || '';
        this.address = patient.Address__c || '';
        this.bloodGroup = patient.Blood_Group__c || '';
        this.disease = patient.Disease__c || '';
        this.status = patient.Status__c || 'Registered';
        this.appointmentId = patient.Appointment__c || '';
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
                const patient = store.patients.find(
                    (item) => item.Id === this.recordId
                );
                if (patient) {
                    this.populateForm(patient);
                }
            } catch (error) {
                showErrorToast(this, error.message, 'Failed to reset form');
            } finally {
                this.isLoading = false;
            }
            return;
        }

        this.patientName = '';
        this.gender = '';
        this.dob = '';
        this.phone = '';
        this.email = '';
        this.address = '';
        this.bloodGroup = '';
        this.disease = '';
        this.status = 'Registered';
        this.appointmentId = '';
    }

    handleSave() {
        if (this.isReadOnly) {
            return;
        }

        const patient = {
            Patient_Name__c: this.patientName,
            Gender__c: this.gender,
            DOB__c: this.dob || '',
            Phone__c: this.phone,
            Email__c: this.email,
            Address__c: this.address,
            Blood_Group__c: this.bloodGroup,
            Disease__c: this.disease,
            Status__c: this.status,
            Appointment__c: this.appointmentId || ''
        };

        this.isSaving = true;
        try {
            const store = getDummyStore();

            if (this.recordId) {
                const index = store.patients.findIndex(
                    (item) => item.Id === this.recordId
                );
                if (index === -1) {
                    throw new Error('Patient not found.');
                }
                store.patients[index] = {
                    ...store.patients[index],
                    ...patient,
                    Id: this.recordId
                };
                showSuccessToast(this, 'Patient updated successfully.');
            } else {
                const counter = store.counters.patient;
                const newPatient = {
                    ...patient,
                    Id: `pat-${String(counter).padStart(3, '0')}`,
                    Name: `PAT-${String(counter).padStart(3, '0')}`
                };
                store.counters.patient += 1;
                store.patients.push(newPatient);
                showSuccessToast(this, 'Patient created successfully.');
            }

            this.dispatchEvent(new CustomEvent('saved'));
        } catch (error) {
            showErrorToast(this, error.message, 'Save failed');
        } finally {
            this.isSaving = false;
        }
    }
}
