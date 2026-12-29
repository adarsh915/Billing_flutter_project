import '../models/customer_rate.dart';

/// Initial dummy rate sheets keyed by `"<partyCode>|<purchase|sale>"`.
const Map<String, List<CustomerRateLine>> initialCustomerRatesDummy = {
  '1|sale': [
    CustomerRateLine(
      itemCode: 'HEENG',
      name: 'HING JEERA PEANUTS',
      quantity: 1,
      ratePaise: 16500,
    ),
    CustomerRateLine(
      itemCode: 'ITM0001',
      name: 'KAJU KATLI #1',
      quantity: 2,
      ratePaise: 5200,
    ),
  ],
  '1|purchase': [
    CustomerRateLine(
      itemCode: 'HEENG',
      name: 'HING JEERA PEANUTS',
      quantity: 5,
      ratePaise: 13500,
    ),
  ],
};
