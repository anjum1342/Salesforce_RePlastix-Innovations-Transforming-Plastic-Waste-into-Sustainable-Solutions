@isTest
public class InventoryManagerTest {

    @testSetup
    static void setupTestData() {
        Re_Plastic_Innovations_Recycled_Product__c product = new Re_Plastic_Innovations_Recycled_Product__c(
            Name = 'Test Product',
            Stock_Level__c = 50,
            Threshold__c = 10
        );
        insert product;

        List<Re_Plastic_Innovations_Order__c> orders = new List<Re_Plastic_Innovations_Order__c>{
            new Re_Plastic_Innovations_Order__c(Recycled_Product__c = product.Id, Quantity__c = 20),
            new Re_Plastic_Innovations_Order__c(Recycled_Product__c = product.Id, Quantity__c = 40)
        };
        insert orders;
    }

    @isTest
    static void testProcessOrderStock() {
        List<Re_Plastic_Innovations_Order__c> orders =
            [SELECT Id, Recycled_Product__c, Quantity__c FROM Re_Plastic_Innovations_Order__c];

        Test.startTest();
        InventoryManager.processOrderStock(orders);
        Test.stopTest();

        Re_Plastic_Innovations_Recycled_Product__c product =
            [SELECT Stock_Level__c FROM Re_Plastic_Innovations_Recycled_Product__c];
        System.assertEquals(10, product.Stock_Level__c, 'Stock should reduce correctly');

        List<Re_Plastic_Innovations_Restock_Request__c> requests =
            [SELECT Id FROM Re_Plastic_Innovations_Restock_Request__c WHERE Status__c = 'Pending'];
        System.assertEquals(2, requests.size(), 'One request from setup trigger, one from this call');
    }

    @isTest
    static void testProcessRestockApproval() {
        List<Re_Plastic_Innovations_Restock_Request__c> restocks =
            [SELECT Id, Product__c, Requested_Quantity__c FROM Re_Plastic_Innovations_Restock_Request__c];
        for (Re_Plastic_Innovations_Restock_Request__c req : restocks) {
            req.Status__c = 'Approved';
        }
        update restocks;

        Decimal initialStock = [SELECT Stock_Level__c FROM Re_Plastic_Innovations_Recycled_Product__c].Stock_Level__c;
        Decimal totalRestock = 0;
        for (Re_Plastic_Innovations_Restock_Request__c req : restocks) {
            totalRestock += req.Requested_Quantity__c;
        }

        Test.startTest();
        InventoryManager.processRestockApproval(restocks);
        Test.stopTest();

        Decimal finalStock = [SELECT Stock_Level__c FROM Re_Plastic_Innovations_Recycled_Product__c].Stock_Level__c;
        System.assertEquals(initialStock + totalRestock, finalStock, 'Stock should increase after approval');
    }
}
