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

export default class StaffForm extends LightningElement {
    @api recordId;
    @api viewMode = false;

    staffName = '';
    role = '';
    department = '';
    phone = '';

    isLoading = false;
    isSaving = false;
    formLoaded = false;

    connectedCallback() {
        this.loadFormData();
    }

    loadFormData() {
        this.isLoading = true;
        try {
            if (this.recordId) {
                const store = getDummyStore();
                const staff = store.staff.find((item) => item.Id === this.recordId);
                if (!staff) {
                    throw new Error('Staff not found.');
                }
                this.populateForm(staff);
            }
        } catch (error) {
            showErrorToast(this, error.message, 'Failed to load staff form');
        } finally {
            this.formLoaded = true;
            this.isLoading = false;
        }
    }

    get formTitle() {
        if (this.viewMode) {
            return 'View Staff';
        }
        return this.recordId ? 'Edit Staff' : 'Staff Registration';
    }

    get isReadOnly() {
        return this.viewMode;
    }

    get isSubmitDisabled() {
        return this.isReadOnly || this.isSaving;
    }

    populateForm(staff) {
        this.staffName = staff.Staff_Name__c || '';
        this.role = staff.Role__c || '';
        this.department = staff.Department__c || '';
        this.phone = staff.Phone__c || '';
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
                const staff = store.staff.find((item) => item.Id === this.recordId);
                if (staff) {
                    this.populateForm(staff);
                }
            } catch (error) {
                showErrorToast(this, error.message, 'Failed to reset form');
            } finally {
                this.isLoading = false;
            }
            return;
        }

        this.staffName = '';
        this.role = '';
        this.department = '';
        this.phone = '';
    }

    handleSave() {
        if (this.isReadOnly) {
            return;
        }

        const staff = {
            Staff_Name__c: this.staffName,
            Role__c: this.role,
            Department__c: this.department,
            Phone__c: this.phone
        };

        this.isSaving = true;
        try {
            const store = getDummyStore();

            if (this.recordId) {
                const index = store.staff.findIndex(
                    (item) => item.Id === this.recordId
                );
                if (index === -1) {
                    throw new Error('Staff not found.');
                }
                store.staff[index] = {
                    ...store.staff[index],
                    ...staff,
                    Id: this.recordId
                };
                showSuccessToast(this, 'Staff updated successfully.');
            } else {
                const counter = store.counters.staff;
                const newStaff = {
                    ...staff,
                    Id: `stf-${String(counter).padStart(3, '0')}`,
                    Name: `STF-${String(counter).padStart(3, '0')}`
                };
                store.counters.staff += 1;
                store.staff.push(newStaff);
                showSuccessToast(this, 'Staff created successfully.');
            }

            this.dispatchEvent(new CustomEvent('saved'));
        } catch (error) {
            showErrorToast(this, error.message, 'Save failed');
        } finally {
            this.isSaving = false;
        }
    }
}
