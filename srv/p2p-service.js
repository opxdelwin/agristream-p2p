const cds = require('@sap/cds');

module.exports = cds.service.impl(async function () {

    const { PurchaseRequisitions, PRItems, Materials } = this.entities;

    /**
     * Before CREATE / UPDATE of a PR — calculate totalValue from line items
     * Also auto-compute lineValue for each item
     */
    this.before(['CREATE', 'UPDATE'], 'PurchaseRequisitions', async (req) => {
        const pr = req.data;

        if (pr.items && Array.isArray(pr.items)) {
            let total = 0;
            for (const item of pr.items) {
                // Auto-calculate line value if unit price + quantity are set
                if (item.quantity && item.unitPrice) {
                    item.lineValue = Number((item.quantity * item.unitPrice).toFixed(2));
                    total += item.lineValue;
                }
            }
            pr.totalValue = Number(total.toFixed(2));
        }
    });

    /**
     * Auto-number PR items (10, 20, 30...)
     */
    this.before(['CREATE'], 'PurchaseRequisitions', async (req) => {
        const pr = req.data;
        if (pr.items && Array.isArray(pr.items)) {
            pr.items.forEach((item, idx) => {
                if (!item.itemNumber) {
                    item.itemNumber = (idx + 1) * 10;
                }
            });
        }
    });

    /**
     * Action: submit()
     * Moves PR from DRAFT to SUBMITTED; validates that items exist
     */
    this.on('submit', 'PurchaseRequisitions', async (req) => {
        const { ID } = req.params[0];
        const pr = await SELECT.one.from(PurchaseRequisitions).where({ ID });

        if (!pr) {
            return req.error(404, `Purchase Requisition not found`);
        }
        if (pr.status !== 'DRAFT') {
            return req.error(400, `Only DRAFT requisitions can be submitted. Current status: ${pr.status}`);
        }

        const items = await SELECT.from(PRItems).where({ requisition_ID: ID });
        if (items.length === 0) {
            return req.error(400, `Cannot submit a PR without line items`);
        }

        await UPDATE(PurchaseRequisitions).set({ status: 'SUBMITTED' }).where({ ID });
        return await SELECT.one.from(PurchaseRequisitions).where({ ID });
    });

    /**
     * Action: approve()
     * Moves PR from SUBMITTED to APPROVED
     */
    this.on('approve', 'PurchaseRequisitions', async (req) => {
        const { ID } = req.params[0];
        const { approverName, remarks } = req.data;

        const pr = await SELECT.one.from(PurchaseRequisitions).where({ ID });

        if (!pr) {
            return req.error(404, `Purchase Requisition not found`);
        }
        if (pr.status !== 'SUBMITTED') {
            return req.error(400, `Only SUBMITTED requisitions can be approved. Current status: ${pr.status}`);
        }

        const approvalNote = `Approved by ${approverName || 'System'}${remarks ? ': ' + remarks : ''}`;
        const existingRemarks = pr.remarks ? pr.remarks + ' | ' : '';

        await UPDATE(PurchaseRequisitions)
            .set({ status: 'APPROVED', remarks: existingRemarks + approvalNote })
            .where({ ID });

        return await SELECT.one.from(PurchaseRequisitions).where({ ID });
    });

    /**
     * Action: reject()
     * Moves PR from SUBMITTED to REJECTED
     */
    this.on('reject', 'PurchaseRequisitions', async (req) => {
        const { ID } = req.params[0];
        const { approverName, reason } = req.data;

        const pr = await SELECT.one.from(PurchaseRequisitions).where({ ID });

        if (!pr) {
            return req.error(404, `Purchase Requisition not found`);
        }
        if (pr.status !== 'SUBMITTED') {
            return req.error(400, `Only SUBMITTED requisitions can be rejected. Current status: ${pr.status}`);
        }

        const rejectionNote = `Rejected by ${approverName || 'System'}: ${reason || 'No reason provided'}`;
        const existingRemarks = pr.remarks ? pr.remarks + ' | ' : '';

        await UPDATE(PurchaseRequisitions)
            .set({ status: 'REJECTED', remarks: existingRemarks + rejectionNote })
            .where({ ID });

        return await SELECT.one.from(PurchaseRequisitions).where({ ID });
    });

    /**
     * Action: convertToPO()
     * Simulates converting an APPROVED PR to a Purchase Order
     * In a real system this would create a PO document; here we just update status and return a PO number
     */
    this.on('convertToPO', 'PurchaseRequisitions', async (req) => {
        const { ID } = req.params[0];
        const pr = await SELECT.one.from(PurchaseRequisitions).where({ ID });

        if (!pr) {
            return req.error(404, `Purchase Requisition not found`);
        }
        if (pr.status !== 'APPROVED') {
            return req.error(400, `Only APPROVED requisitions can be converted to PO. Current status: ${pr.status}`);
        }

        // Generate a pseudo PO number
        const poNumber = 'PO-' + Date.now().toString().slice(-8);
        const poNote = `Converted to ${poNumber}`;
        const existingRemarks = pr.remarks ? pr.remarks + ' | ' : '';

        await UPDATE(PurchaseRequisitions)
            .set({ status: 'CONVERTED_TO_PO', remarks: existingRemarks + poNote })
            .where({ ID });

        return poNumber;
    });

    /**
     * Validation: Ensure material code is unique when creating a Material
     */
    this.before('CREATE', 'Materials', async (req) => {
        const { materialCode } = req.data;
        if (materialCode) {
            const existing = await SELECT.one.from(Materials).where({ materialCode });
            if (existing) {
                return req.error(400, `Material with code ${materialCode} already exists`);
            }
        }
    });

});
