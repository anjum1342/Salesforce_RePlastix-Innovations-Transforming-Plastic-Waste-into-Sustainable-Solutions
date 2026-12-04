public class InventoryManager {

    // Reduces stock after an order, or raises a restock request when stock is insufficient
    public static void processOrderStock(List<Re_Plastic_Innovations_Order__c> orderList) {
        Set<Id> productIds = new Set<Id>();
        for (Re_Plastic_Innovations_Order__c o : orderList) {
            productIds.add(o.Recycled_Product__c);
        }

        Map<Id, Re_Plastic_Innovations_Recycled_Product__c> productMap =
            new Map<Id, Re_Plastic_Innovations_Recycled_Product__c>(
                [SELECT Id, Stock_Level__c, Threshold__c
                 FROM Re_Plastic_Innovations_Recycled_Product__c
                 WHERE Id IN :productIds]);

        List<Re_Plastic_Innovations_Recycled_Product__c> productsToUpdate =
            new List<Re_Plastic_Innovations_Recycled_Product__c>();
        List<Re_Plastic_Innovations_Restock_Request__c> restockRequests =
            new List<Re_Plastic_Innovations_Restock_Request__c>();

        for (Re_Plastic_Innovations_Order__c o : orderList) {
            Re_Plastic_Innovations_Recycled_Product__c product = productMap.get(o.Recycled_Product__c);
            if (product != null) {
                if (product.Stock_Level__c >= o.Quantity__c) {
                    product.Stock_Level__c -= o.Quantity__c;
                    productsToUpdate.add(product);
                } else {
                    restockRequests.add(new Re_Plastic_Innovations_Restock_Request__c(
                        Product__c = product.Id,
                        Requested_Quantity__c = o.Quantity__c - product.Stock_Level__c,
                        Status__c = 'Pending'
                    ));
                }
            }
        }

        if (!productsToUpdate.isEmpty()) { update productsToUpdate; }
        if (!restockRequests.isEmpty()) { insert restockRequests; }
    }

    // Increases stock after a restock request is approved
    public static void processRestockApproval(List<Re_Plastic_Innovations_Restock_Request__c> restockList) {
        Set<Id> productIds = new Set<Id>();
        for (Re_Plastic_Innovations_Restock_Request__c r : restockList) {
            if (r.Status__c == 'Approved') { productIds.add(r.Product__c); }
        }

        Map<Id, Re_Plastic_Innovations_Recycled_Product__c> productMap =
            new Map<Id, Re_Plastic_Innovations_Recycled_Product__c>(
                [SELECT Id, Stock_Level__c
                 FROM Re_Plastic_Innovations_Recycled_Product__c
                 WHERE Id IN :productIds]);

        List<Re_Plastic_Innovations_Recycled_Product__c> productsToUpdate =
            new List<Re_Plastic_Innovations_Recycled_Product__c>();

        for (Re_Plastic_Innovations_Restock_Request__c r : restockList) {
            if (productMap.containsKey(r.Product__c)) {
                Re_Plastic_Innovations_Recycled_Product__c product = productMap.get(r.Product__c);
                product.Stock_Level__c += r.Requested_Quantity__c;
                productsToUpdate.add(product);
            }
        }

        if (!productsToUpdate.isEmpty()) { update productsToUpdate; }
    }
}
