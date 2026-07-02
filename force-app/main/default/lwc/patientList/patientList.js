import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import LightningConfirm from 'lightning/confirm';

const COLUMNS = [
    { label: 'Patient ID', fieldName: 'Name', type: 'text' },
    { label: 'Patient Name', fieldName: 'Patient_Name__c', type: 'text' },
    { label: 'Gender', fieldName: 'Gender__c', type: 'text' },
    { label: 'DOB', fieldName: 'DOB__c', type: 'date-local' },
    { label: 'Phone', fieldName: 'Phone__c', type: 'phone' },
    { label: 'Blood Group', fieldName: 'Blood_Group__c', type: 'text' },
    { label: 'Disease', fieldName: 'Disease__c', type: 'text' },
    { label: 'Status', fieldName: 'Status__c', type: 'text' },
    { type: 'action', typeAttributes: { rowActions: { fieldName: 'actions' } } }
];

const ROW_ACTIONS = [
    { label: 'View', name: 'view' },
    { label: 'Edit', name: 'edit' },
    { label: 'Delete', name: 'delete' }
];

const STATUS_OPTIONS = [
    { label: 'All Statuses', value: '' },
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

export default class PatientList extends LightningElement {
    columns = COLUMNS;
    statusOptions = STATUS_OPTIONS;

    patients = [];
    filteredPatients = [];
    searchKey = '';
    statusFilter = '';
    isLoading = true;
    isDeleting = false;

    _refreshToken = 0;

    connectedCallback() {
        this.loadPatients();
    }

    @api
    get refreshToken() {
        return this._refreshToken;
    }

    set refreshToken(value) {
        this._refreshToken = value;
        this.loadPatients();
    }

    loadPatients() {
        this.isLoading = true;
        try {
            const data = cloneList(getDummyStore().patients);
            this.patients = data.map((patient) => ({
                ...patient,
                actions: ROW_ACTIONS
            }));
            this.applyFilters();
        } catch (error) {
            showErrorToast(this, error.message, 'Failed to load patients');
        } finally {
            this.isLoading = false;
        }
    }

    get hasPatients() {
        return this.filteredPatients.length > 0;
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

        this.filteredPatients = this.patients.filter((patient) => {
            const matchesSearch =
                !search ||
                (patient.Name && patient.Name.toLowerCase().includes(search)) ||
                (patient.Patient_Name__c &&
                    patient.Patient_Name__c.toLowerCase().includes(search)) ||
                (patient.Phone__c && patient.Phone__c.includes(search));

            const matchesStatus =
                !this.statusFilter || patient.Status__c === this.statusFilter;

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
                message: `Delete patient "${row.Patient_Name__c}"?`,
                label: 'Confirm Delete',
                theme: 'warning'
            });

            if (!confirmed) {
                return;
            }

            this.isDeleting = true;
            try {
                const store = getDummyStore();
                store.patients = store.patients.filter(
                    (patient) => patient.Id !== row.Id
                );
                showSuccessToast(this, 'Patient deleted successfully.');
                this.loadPatients();
            } catch (error) {
                showErrorToast(this, error.message, 'Delete failed');
            } finally {
                this.isDeleting = false;
            }
        }
    }
}
