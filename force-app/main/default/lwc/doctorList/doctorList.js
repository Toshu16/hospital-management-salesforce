import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import LightningConfirm from 'lightning/confirm';

const COLUMNS = [
    { label: 'Doctor ID', fieldName: 'Name', type: 'text' },
    { label: 'Doctor Name', fieldName: 'Doctor_Name__c', type: 'text' },
    { label: 'Specialization', fieldName: 'Specialization__c', type: 'text' },
    { label: 'Experience', fieldName: 'Experience__c', type: 'number' },
    { label: 'Phone', fieldName: 'Phone__c', type: 'phone' },
    { label: 'Email', fieldName: 'Email__c', type: 'email' },
    { type: 'action', typeAttributes: { rowActions: { fieldName: 'actions' } } }
];

const ROW_ACTIONS = [
    { label: 'View', name: 'view' },
    { label: 'Edit', name: 'edit' },
    { label: 'Delete', name: 'delete' }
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

export default class DoctorList extends LightningElement {
    columns = COLUMNS;

    doctors = [];
    filteredDoctors = [];
    searchKey = '';
    isLoading = true;
    isDeleting = false;

    _refreshToken = 0;

    connectedCallback() {
        this.loadDoctors();
    }

    @api
    get refreshToken() {
        return this._refreshToken;
    }

    set refreshToken(value) {
        this._refreshToken = value;
        this.loadDoctors();
    }

    loadDoctors() {
        this.isLoading = true;
        try {
            const data = cloneList(getDummyStore().doctors);
            this.doctors = data.map((doctor) => ({
                ...doctor,
                actions: ROW_ACTIONS
            }));
            this.applyFilters();
        } catch (error) {
            showErrorToast(this, error.message, 'Failed to load doctors');
        } finally {
            this.isLoading = false;
        }
    }

    get hasDoctors() {
        return this.filteredDoctors.length > 0;
    }

    handleSearchChange(event) {
        this.searchKey = event.target.value;
        this.applyFilters();
    }

    applyFilters() {
        const search = this.searchKey.trim().toLowerCase();

        this.filteredDoctors = this.doctors.filter((doctor) => {
            if (!search) {
                return true;
            }

            return (
                (doctor.Name && doctor.Name.toLowerCase().includes(search)) ||
                (doctor.Doctor_Name__c &&
                    doctor.Doctor_Name__c.toLowerCase().includes(search)) ||
                (doctor.Specialization__c &&
                    doctor.Specialization__c.toLowerCase().includes(search))
            );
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
                message: `Delete doctor "${row.Doctor_Name__c}"?`,
                label: 'Confirm Delete',
                theme: 'warning'
            });

            if (!confirmed) {
                return;
            }

            this.isDeleting = true;
            try {
                const store = getDummyStore();
                store.doctors = store.doctors.filter(
                    (doctor) => doctor.Id !== row.Id
                );
                showSuccessToast(this, 'Doctor deleted successfully.');
                this.loadDoctors();
            } catch (error) {
                showErrorToast(this, error.message, 'Delete failed');
            } finally {
                this.isDeleting = false;
            }
        }
    }
}
