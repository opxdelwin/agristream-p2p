namespace agristream.p2p;

using { cuid, managed } from '@sap/cds/common';

/**
 * Material Master
 * Represents raw materials, packaging, and MRO items procured by AgriStream
 */
entity Materials : cuid, managed {
    materialCode     : String(20) @mandatory;
    description      : String(200) @mandatory;
    materialType     : String(10);  // ROH (Raw), HALB (Semi), FERT (Finished), VERP (Packaging)
    baseUnit         : String(3);   // KG, EA, L, DR
    materialGroup    : String(20);  // RM-FRT, PK-FLX, MRO-SPR
    valuationClass   : String(10);  // 3000, 7920 etc.
    standardPrice    : Decimal(15, 2);
    currency         : String(3) default 'INR';
    plant            : String(10);  // AGBH or AGPN
    hsnCode          : String(10);
    isActive         : Boolean default true;

    // Associations
    requisitionItems : Composition of many PRItems on requisitionItems.material = $self;
}

/**
 * Vendor Master (Business Partner)
 * Suppliers that AgriStream procures from
 */
entity Vendors : cuid, managed {
    vendorCode       : String(20) @mandatory;
    vendorName       : String(200) @mandatory;
    city             : String(100);
    country          : String(3) default 'IN';
    gstin            : String(15);
    pan              : String(10);
    paymentTerms     : String(10);  // ZN30, ZN45, ZN60
    incoterms        : String(10);  // FOR, CIF, EXW
    accountGroup     : String(10) default 'LIEF';
    isActive         : Boolean default true;

    // Associations
    requisitions     : Association to many PurchaseRequisitions on requisitions.preferredVendor = $self;
}

/**
 * Purchase Requisition Header
 * Internal demand request from user department
 */
entity PurchaseRequisitions : cuid, managed {
    prNumber          : String(20) @mandatory;
    requisitionDate   : Date;
    requestedBy       : String(100);
    department        : String(50);   // PRODUCTION, MAINTENANCE, QUALITY, ADMIN
    plant             : String(10);   // AGBH or AGPN
    purchasingGroup   : String(5);    // P01, P02, P03
    preferredVendor   : Association to Vendors;
    deliveryDate      : Date;
    totalValue        : Decimal(15, 2) default 0;
    currency          : String(3) default 'INR';
    status            : String(20) default 'DRAFT';
    // DRAFT, SUBMITTED, APPROVED, REJECTED, CONVERTED_TO_PO
    remarks           : String(500);

    // Composition: header owns items
    items             : Composition of many PRItems on items.requisition = $self;
}

/**
 * Purchase Requisition Line Items
 */
entity PRItems : cuid {
    requisition       : Association to PurchaseRequisitions;
    itemNumber        : Integer;
    material          : Association to Materials;
    quantity          : Decimal(13, 3) @mandatory;
    unit              : String(3);
    unitPrice         : Decimal(15, 2);
    lineValue         : Decimal(15, 2);
    deliveryDate      : Date;
    notes             : String(200);
}
