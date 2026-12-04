# RePlastix Innovations: Transforming Plastic Waste into Sustainable Products

A Salesforce capstone project that automates plastic waste recycling, order management, inventory tracking and reporting for RePlastix Innovations, a plastic and recycled waste management organization.

## Features
- Data model of five custom objects with lookup relationships
- Role hierarchy, custom profiles, users, organization-wide defaults and sharing rules
- Formula field and validation rules for data quality
- Automatic restock requests when stock is insufficient
- Automatic stock update after a restock request is approved
- Email notification to the warehouse team after approval

## Data Model
| Object | Purpose | Key Fields |
|---|---|---|
| Plastic Waste | Collected plastic waste batches | Weight, Type, Collection Date, Status, Recycling Center, Location |
| Recycling Center | Processing facilities | Location, Capacity |
| Recycled Product | Recycled product inventory | Stock Level, Threshold, Price |
| Order | Customer orders | Customer, Recycled Product, Quantity, Delivery Date |
| Restock Request | Requests to replenish stock | Product, Requested Quantity, Status |

## Security
- **Roles:** Recycling Manager and Sales Representative report to CEO. Warehouse Supervisor reports to Sales Representative.
- **Profiles:** Platform 1, Platform 2 and Platform 3, each with different object permissions.
- **Record-level security:** organization-wide defaults set to Private, with read-only sharing rules.

## How It Works
1. A customer order is created for a recycled product.
2. If stock is sufficient, the stock level is reduced.
3. If stock is insufficient, a Restock Request with the status Pending is created for the shortfall.
4. When the request is approved, the stock level is increased.
5. An email notification is sent to the warehouse team.

## Repository Structure
```
RePlastix-Innovations/
|-- README.md
|-- RePlastix_Project_Documentation.docx
`-- apex/
    |-- classes/
    |   |-- InventoryManager.cls
    |   |-- EmailNotificationHelper.cls
    |   `-- InventoryManagerTest.cls
    `-- triggers/
        |-- UpdateStockAfterOrder.trigger
        `-- UpdateStockAfterRestockApproval.trigger
```

## Technologies
Salesforce Platform, Lightning Experience, Apex, Flow Builder, Developer Console, Reports and Dashboards

## Setup Note
Objects, fields, tabs, the Lightning app, roles, profiles, users and sharing rules are configured in the Salesforce org through Setup. Deploy the Apex classes and triggers from the `apex/` folder, and replace the placeholder address in `EmailNotificationHelper.cls` with the real warehouse manager email.

## Author
Pune Anjum
