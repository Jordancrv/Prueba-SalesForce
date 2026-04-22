import { LightningElement, api, wire } from 'lwc';
import getEngagementSummary from '@salesforce/apex/EngagementController.getEngagementSummary';
import createFollowUpTask from '@salesforce/apex/EngagementController.createFollowUpTask';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class EngagementSummary extends LightningElement {
    @api recordId;

    amount = 0;
    completedTasks = 0;
    upcomingEvents = 0;

    engagementName;

    @wire(getEngagementSummary, { engagementId: '$recordId' })
    wiredData({ data, error }) {
        if (data) {
            this.amount = data.amount;
            this.completedTasks = data.completedTasks;
            this.upcomingEvents = data.upcomingEvents;
        }
    }

    handleClick() {
        createFollowUpTask({
            engagementId: this.recordId,
            engagementName: this.engagementName || 'Engagement'
        })
        .then(() => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Follow-up Task created',
                    variant: 'success'
                })
            );
        })
        .catch(error => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: error.body.message,
                    variant: 'error'
                })
            );
        });
    }
}