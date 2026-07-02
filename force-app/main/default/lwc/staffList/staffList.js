import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import LightningConfirm from 'lightning/confirm';

const COLUMNS = [
    { label: 'Staff ID', fieldName: 'Name', type: 'text' },
    { label: 'Staff Name', fieldName: 'Staff_Name__c', type: 'text' },
    { label: 'Role', fieldName: 'Role__c', type: 'text' },
    { label: 'Department', fieldName: 'Department__c', type: 'text' },
    { label: 'Phone', fieldName: 'Phone__c', type: 'phone' },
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

export default class StaffList extends LightningElement {
    columns = COLUMNS;

    staffMembers = [];
    filteredStaff = [];
    searchKey = '';
    isLoading = true;
    isDeleting = false;

    _refreshToken = 0;

    connectedCallback() {
        this.loadStaff();
    }

    @api
    get refreshToken() {
        return this._refreshToken;
    }

    set refreshToken(value) {
        this._refreshToken = value;
        this.loadStaff();
    }

    loadStaff() {
        this.isLoading = true;
        try {
            const data = cloneList(getDummyStore().staff);
            this.staffMembers = data.map((staff) => ({
                ...staff,
                actions: ROW_ACTIONS
            }));
            this.applyFilters();
        } catch (error) {
            showErrorToast(this, error.message, 'Failed to load staff');
        } finally {
            this.isLoading = false;
        }
    }

    get hasStaff() {
        return this.filteredStaff.length > 0;
    }

    handleSearchChange(event) {
        this.searchKey = event.target.value;
        this.applyFilters();
    }

    applyFilters() {
        const search = this.searchKey.trim().toLowerCase();

        this.filteredStaff = this.staffMembers.filter((staff) => {
            if (!search) {
                return true;
            }

            return (
                (staff.Name && staff.Name.toLowerCase().includes(search)) ||
                (staff.Staff_Name__c &&
                    staff.Staff_Name__c.toLowerCase().includes(search)) ||
                (staff.Role__c && staff.Role__c.toLowerCase().includes(search)) ||
                (staff.Department__c &&
                    staff.Department__c.toLowerCase().includes(search))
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
                message: `Delete staff member "${row.Staff_Name__c}"?`,
                label: 'Confirm Delete',
                theme: 'warning'
            });

            if (!confirmed) {
                return;
            }

            this.isDeleting = true;
            try {
                const store = getDummyStore();
                store.staff = store.staff.filter((staff) => staff.Id !== row.Id);
                showSuccessToast(this, 'Staff member deleted successfully.');
                this.loadStaff();
            } catch (error) {
                showErrorToast(this, error.message, 'Delete failed');
            } finally {
                this.isDeleting = false;
            }
        }
    }
}
