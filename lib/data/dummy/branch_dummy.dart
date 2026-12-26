import '../models/branch.dart';

/// Initial dummy branch records for multi-outlet POS management.
const List<Branch> initialBranchesDummy = [
  Branch(
    id: '1',
    name: 'Main Branch',
    address: 'Plot 12, Sector 18 Market',
    state: 'Uttar Pradesh',
    gstinNo: '09ABCDE1234F1Z5',
    cityAndPincode: 'Noida - 201301',
    ipAddress: '192.168.1.10',
    databaseName: 'smartserv_main',
    user: 'sa',
    passcode: 'main_demo_code',
  ),
  Branch(
    id: '2',
    name: 'Connaught Place Outlet',
    address: 'Block B-24, Inner Circle',
    state: 'Delhi',
    gstinNo: '07ABCDE1234F1Z9',
    cityAndPincode: 'New Delhi - 110001',
    ipAddress: '192.168.1.20',
    databaseName: 'smartserv_cp',
    user: 'sa',
    passcode: 'cp_demo_code',
  ),
  Branch(
    id: '3',
    name: 'Mall Road Branch',
    address: 'Shop 45, Ground Floor, City Plaza',
    state: 'Haryana',
    gstinNo: '06ABCDE1234F1Z1',
    cityAndPincode: 'Gurugram - 122001',
    ipAddress: '192.168.1.30',
    databaseName: 'smartserv_ggn',
    user: 'sa',
    passcode: 'ggn_demo_code',
  ),
];
