@isTest
private class test_Test {

    @isTest
    static void testConstructor() {
        Test.startTest();
        test instance = new test();
        Test.stopTest();

        System.assertNotEquals(null, instance, 'The test class instance should be instantiated.');
    }
}