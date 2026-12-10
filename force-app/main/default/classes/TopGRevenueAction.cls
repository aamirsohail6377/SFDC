public with sharing class TopGRevenueAction {

    public class Request {
        @InvocableVariable(
            label='Doctor Id'
            description='Salesforce Id of the Medical Professional (doctor or chemist) to get revenue for.'
            required=true)
        public String doctorId;
    }

    public class Response {
        @InvocableVariable(
            label='Total Won Revenue'
            description='Unified closed-won revenue for the doctor from the TopG calculated insight.')
        public Decimal totalWonRevenue;

        @InvocableVariable(label='Currency Code')
        public String currencyCode;

        @InvocableVariable(
            label='Message'
            description='Readable result or error message.')
        public String message;
    }

    @InvocableMethod(
        label='Get Doctor Revenue'
        description='Returns the unified closed-won revenue of a doctor from the TopG calculated insight, using the doctor\'s Salesforce Id.')
    public static List<Response> getRevenue(List<Request> requests) {
        List<Response> results = new List<Response>();

        for (Request req : requests) {
            Response res = new Response();
            res.totalWonRevenue = 0;

            try {
                String doctorId = String.escapeSingleQuotes(req.doctorId.trim());

                ConnectApi.CdpQueryInput input = new ConnectApi.CdpQueryInput();
                // Column order matters: rowData[0], [1], [2] follow this SELECT order
                input.sql = 'SELECT "doctor_id__c", "currency_code__c", "total_won_revenue__c" ' +
                            'FROM "TopG__cio" ' +
                            'WHERE "doctor_id__c" = \'' + doctorId + '\'';

                ConnectApi.CdpQueryOutputV2 output = ConnectApi.CdpQuery.queryAnsiSqlV2(input);

                if (output == null || output.data == null || output.data.isEmpty()) {
                    res.message = 'No revenue found for doctor ' + req.doctorId + '.';
                } else {
                    List<Object> row = output.data[0].rowData;
                    Object currencyCode = row.size() > 1 ? row[1] : null;
                    Object revenue      = row.size() > 2 ? row[2] : null;

                    res.currencyCode = currencyCode == null ? null : String.valueOf(currencyCode);
                    res.totalWonRevenue = revenue == null ? 0 : Decimal.valueOf(String.valueOf(revenue));
                    res.message = 'Total closed-won revenue: ' + res.totalWonRevenue.setScale(0).format();
                }
            } catch (Exception e) {
                res.message = 'Could not read the calculated insight: ' + e.getMessage();
            }

            results.add(res);
        }
        return results;
    }
}