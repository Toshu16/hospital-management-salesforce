import { LightningElement, api } from 'lwc';

const MENU_ITEMS = [
    { id: 'dashboard', label: 'Dashboard', icon: 'utility:metrics' },
    { id: 'patients', label: 'Patients', icon: 'utility:user' },
    { id: 'doctors', label: 'Doctors', icon: 'utility:people' },
    { id: 'appointments', label: 'Appointments', icon: 'utility:event' },
    { id: 'staff', label: 'Staff', icon: 'utility:groups' }
];

export default class Sidebar extends LightningElement {
    @api activeMenu = 'dashboard';

    isMobileOpen = false;

    menuItems = MENU_ITEMS;

    get sidebarClass() {
        return this.isMobileOpen ? 'sidebar sidebar_open' : 'sidebar';
    }

    get menuItemsWithState() {
        return this.menuItems.map((item) => ({
            ...item,
            itemClass: this.getMenuItemClass(item.id),
            ariaCurrent: item.id === this.activeMenu ? 'page' : 'false'
        }));
    }

    getMenuItemClass(menuId) {
        const classes = [
            'slds-nav-vertical__action',
            'sidebar__nav-action'
        ];

        if (menuId === this.activeMenu) {
            classes.push('sidebar__nav-action_active');
        }

        return classes.join(' ');
    }

    handleMenuClick(event) {
        const page = event.currentTarget.dataset.id;
        this.isMobileOpen = false;

        this.dispatchEvent(
            new CustomEvent('navigate', {
                detail: page,
                bubbles: true,
                composed: true
            })
        );
    }

    handleLogout() {
        this.isMobileOpen = false;

        this.dispatchEvent(
            new CustomEvent('logout', {
                bubbles: true,
                composed: true
            })
        );
    }

    handleMobileToggle() {
        this.isMobileOpen = !this.isMobileOpen;
    }

    handleOverlayClick() {
        this.isMobileOpen = false;
    }

    handleKeyDown(event) {
        if (event.key === 'Escape' && this.isMobileOpen) {
            this.isMobileOpen = false;
        }
    }
}
