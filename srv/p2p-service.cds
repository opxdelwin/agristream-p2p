using { agristream.p2p as p2p } from '../db/schema';

/**
 * Procure-to-Pay Service
 * Exposes OData endpoints for managing Materials, Vendors, and Purchase Requisitions
 */
service P2PService @(path: '/p2p') {

    @odata.draft.enabled
    entity Materials            as projection on p2p.Materials;

    @odata.draft.enabled
    entity Vendors              as projection on p2p.Vendors;

    @odata.draft.enabled
    @cds.redirection.target: true
    entity PurchaseRequisitions as projection on p2p.PurchaseRequisitions actions {

        // Submit PR for approval
        action submit() returns PurchaseRequisitions;

        // Approve a submitted PR
        action approve(approverName : String, remarks : String) returns PurchaseRequisitions;

        // Reject a submitted PR
        action reject(approverName : String, reason : String) returns PurchaseRequisitions;

        // Convert approved PR to Purchase Order (simulated)
        action convertToPO() returns String;
    };

    entity PRItems              as projection on p2p.PRItems;

    // Dashboard view: summary statistics by status
    @readonly
    view PRStatusSummary as
        select from p2p.PurchaseRequisitions {
            key status,
            count(*) as count : Integer,
            sum(totalValue) as totalValue : Decimal(15, 2)
        }
        group by status;
}
