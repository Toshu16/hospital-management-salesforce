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

    isCollapsed = false;
    isMobileOpen = false;

    menuItems = MENU_ITEMS;

    get sidebarClass() {
        const classes = ['sidebar'];
        if (this.isCollapsed) {
            classes.push('sidebar_collapsed');
        }
        if (this.isMobileOpen) {
            classes.push('sidebar_mobile-open');
        }
        return classes.join(' ');
    }

    get collapseIcon() {
        return this.isCollapsed ? 'utility:chevronright' : 'utility:chevronleft';
    }

    get collapseLabel() {
        return this.isCollapsed ? 'Expand sidebar' : 'Collapse sidebar';
    }

    get menuItemsWithState() {
        return this.menuItems.map((item) => ({
            ...item,
            itemClass: this.getMenuItemClass(item.id),
            ariaCurrent: item.id === this.activeMenu ? 'page' : 'false'
        }));
    }

    getMenuItemClass(menuId) {
        const classes = ['sidebar__nav-item'];
        if (menuId === this.activeMenu) {
            classes.push('sidebar__nav-item_active');
        }
        return classes.join(' ');
    }

    handleMenuClick(event) {
        const menuId = event.currentTarget.dataset.id;
        this.isMobileOpen = false;
        this.dispatchEvent(
            new CustomEvent('navigate', {
                detail: { menuId },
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

    handleToggleCollapse() {
        this.isCollapsed = !this.isCollapsed;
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
