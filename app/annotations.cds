using P2PService from '../srv/p2p-service';

/**
 * UI Annotations for Fiori Elements
 * These generate List Report + Object Page screens automatically
 */

// ==================== Materials ====================
annotate P2PService.Materials with @(
    UI.HeaderInfo: {
        TypeName: 'Material',
        TypeNamePlural: 'Materials',
        Title: { Value: materialCode },
        Description: { Value: description }
    },
    UI.LineItem: [
        { $Type: 'UI.DataField', Value: materialCode, Label: 'Material Code' },
        { $Type: 'UI.DataField', Value: description, Label: 'Description' },
        { $Type: 'UI.DataField', Value: materialType, Label: 'Type' },
        { $Type: 'UI.DataField', Value: baseUnit, Label: 'UoM' },
        { $Type: 'UI.DataField', Value: plant, Label: 'Plant' },
        { $Type: 'UI.DataField', Value: standardPrice, Label: 'Std. Price' },
        { $Type: 'UI.DataField', Value: hsnCode, Label: 'HSN Code' }
    ],
    UI.SelectionFields: [ materialCode, materialType, plant, materialGroup ],
    UI.FieldGroup #General: {
        Data: [
            { Value: materialCode, Label: 'Material Code' },
            { Value: description, Label: 'Description' },
            { Value: materialType, Label: 'Material Type' },
            { Value: baseUnit, Label: 'Base Unit' },
            { Value: materialGroup, Label: 'Material Group' }
        ]
    },
    UI.FieldGroup #Valuation: {
        Data: [
            { Value: valuationClass, Label: 'Valuation Class' },
            { Value: standardPrice, Label: 'Standard Price' },
            { Value: currency, Label: 'Currency' },
            { Value: plant, Label: 'Plant' },
            { Value: hsnCode, Label: 'HSN Code' }
        ]
    },
    UI.Facets: [
        { $Type: 'UI.ReferenceFacet', Label: 'General Data', Target: '@UI.FieldGroup#General' },
        { $Type: 'UI.ReferenceFacet', Label: 'Valuation & Plant', Target: '@UI.FieldGroup#Valuation' }
    ]
);

// ==================== Vendors ====================
annotate P2PService.Vendors with @(
    UI.HeaderInfo: {
        TypeName: 'Vendor',
        TypeNamePlural: 'Vendors',
        Title: { Value: vendorCode },
        Description: { Value: vendorName }
    },
    UI.LineItem: [
        { $Type: 'UI.DataField', Value: vendorCode, Label: 'Vendor Code' },
        { $Type: 'UI.DataField', Value: vendorName, Label: 'Vendor Name' },
        { $Type: 'UI.DataField', Value: city, Label: 'City' },
        { $Type: 'UI.DataField', Value: gstin, Label: 'GSTIN' },
        { $Type: 'UI.DataField', Value: paymentTerms, Label: 'Payment Terms' },
        { $Type: 'UI.DataField', Value: incoterms, Label: 'Incoterms' }
    ],
    UI.SelectionFields: [ vendorCode, city, paymentTerms ],
    UI.FieldGroup #VendorGeneral: {
        Data: [
            { Value: vendorCode, Label: 'Vendor Code' },
            { Value: vendorName, Label: 'Vendor Name' },
            { Value: city, Label: 'City' },
            { Value: country, Label: 'Country' }
        ]
    },
    UI.FieldGroup #VendorTax: {
        Data: [
            { Value: gstin, Label: 'GSTIN' },
            { Value: pan, Label: 'PAN' },
            { Value: accountGroup, Label: 'Account Group' }
        ]
    },
    UI.FieldGroup #VendorCommercial: {
        Data: [
            { Value: paymentTerms, Label: 'Payment Terms' },
            { Value: incoterms, Label: 'Incoterms' }
        ]
    },
    UI.Facets: [
        { $Type: 'UI.ReferenceFacet', Label: 'General', Target: '@UI.FieldGroup#VendorGeneral' },
        { $Type: 'UI.ReferenceFacet', Label: 'Tax & Account', Target: '@UI.FieldGroup#VendorTax' },
        { $Type: 'UI.ReferenceFacet', Label: 'Commercial Terms', Target: '@UI.FieldGroup#VendorCommercial' }
    ]
);

// ==================== Purchase Requisitions ====================
annotate P2PService.PurchaseRequisitions with @(
    UI.HeaderInfo: {
        TypeName: 'Purchase Requisition',
        TypeNamePlural: 'Purchase Requisitions',
        Title: { Value: prNumber },
        Description: { Value: status }
    },
    UI.LineItem: [
        { $Type: 'UI.DataField', Value: prNumber, Label: 'PR Number' },
        { $Type: 'UI.DataField', Value: requisitionDate, Label: 'Date' },
        { $Type: 'UI.DataField', Value: requestedBy, Label: 'Requested By' },
        { $Type: 'UI.DataField', Value: department, Label: 'Dept.' },
        { $Type: 'UI.DataField', Value: plant, Label: 'Plant' },
        { $Type: 'UI.DataField', Value: totalValue, Label: 'Total Value' },
        { $Type: 'UI.DataField', Value: status, Label: 'Status' }
    ],
    UI.SelectionFields: [ prNumber, status, plant, department, purchasingGroup ],
    UI.FieldGroup #PRHeader: {
        Data: [
            { Value: prNumber, Label: 'PR Number' },
            { Value: requisitionDate, Label: 'Requisition Date' },
            { Value: requestedBy, Label: 'Requested By' },
            { Value: department, Label: 'Department' },
            { Value: status, Label: 'Status' }
        ]
    },
    UI.FieldGroup #PRLogistics: {
        Data: [
            { Value: plant, Label: 'Plant' },
            { Value: purchasingGroup, Label: 'Purchasing Group' },
            { Value: preferredVendor_ID, Label: 'Preferred Vendor' },
            { Value: deliveryDate, Label: 'Required By' }
        ]
    },
    UI.FieldGroup #PRCommercial: {
        Data: [
            { Value: totalValue, Label: 'Total Value' },
            { Value: currency, Label: 'Currency' },
            { Value: remarks, Label: 'Remarks' }
        ]
    },
    UI.Facets: [
        { $Type: 'UI.ReferenceFacet', Label: 'Header', Target: '@UI.FieldGroup#PRHeader' },
        { $Type: 'UI.ReferenceFacet', Label: 'Logistics', Target: '@UI.FieldGroup#PRLogistics' },
        { $Type: 'UI.ReferenceFacet', Label: 'Commercial', Target: '@UI.FieldGroup#PRCommercial' },
        { $Type: 'UI.ReferenceFacet', Label: 'Line Items', Target: 'items/@UI.LineItem' }
    ]
);

// Virtual criticality field for status colouring in the list
annotate P2PService.PurchaseRequisitions with {
    status @Common.Text: status;
};

// ==================== PR Items ====================
annotate P2PService.PRItems with @(
    UI.LineItem: [
        { $Type: 'UI.DataField', Value: itemNumber, Label: 'Item' },
        { $Type: 'UI.DataField', Value: material_ID, Label: 'Material' },
        { $Type: 'UI.DataField', Value: quantity, Label: 'Qty' },
        { $Type: 'UI.DataField', Value: unit, Label: 'Unit' },
        { $Type: 'UI.DataField', Value: unitPrice, Label: 'Unit Price' },
        { $Type: 'UI.DataField', Value: lineValue, Label: 'Line Value' },
        { $Type: 'UI.DataField', Value: deliveryDate, Label: 'Delivery Date' }
    ]
);
