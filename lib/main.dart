import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // We should add google_fonts or just use default, let's stick to default for now to avoid errors, fallback:
import 'theme/app_theme.dart';
import 'screens/dashboard_screen.dart';
import 'screens/transactions_screen.dart';
import 'models/mpesa_transaction.dart';
import 'services/mpesa_parser.dart';
import 'services/sync_service.dart';
import 'db/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MpesaAnalyzerApp());
}

class MpesaAnalyzerApp extends StatelessWidget {
  const MpesaAnalyzerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'M-Pesa Analyzer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final SyncService _syncService = SyncService();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  int _currentIndex = 0;
  List<MpesaTransaction> _transactions = [];
  bool _isLoading = true;
  String _statusMessage = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Syncing M-Pesa Messages...';
    });

    // Attempt to sync real messages
    int newCount = await _syncService.syncMpesaMessages();

    setState(() {
      if (newCount > 0) {
        _statusMessage = 'Synced \$newCount new transactions!';
      } else {
        _statusMessage = 'Loading transactions...';
      }
    });

    await _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final txs = await _dbHelper.getAllTransactions();
    setState(() {
      _transactions = txs;
      _isLoading = false;
    });
  }

  Future<void> _injectMockData() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Injecting Mock Data...';
    });

    List<String> mockSms = [
      "PK12XYZ confirmed. You have received Ksh1,500.00 from John Doe 0712345678 on 12/3/26 at 1:30 PM. New M-PESA balance is Ksh5,500.00.",
      "PK13ABC confirmed. Ksh500.00 sent to Jane Smith 0787654321 on 10/3/26 at 2:00 PM. New M-PESA balance is Ksh5,000.00. Transaction cost, Ksh12.00.",
      "PK14DEF confirmed. Ksh2,000.00 paid to KPLC PREPAID. on 9/3/26 at 10:15 AM. New M-PESA balance is Ksh3,000.00. Transaction cost, Ksh0.00.",
      "PK15GHI confirmed. Withdraw Ksh1,000.00 from Agent 12345 - Mwakazi Shop on 8/3/26 at 4:45 PM. New M-PESA balance is Ksh2,000.00. Transaction cost, Ksh28.00.",
      "PK16JKL confirmed. You bought Ksh100.00 of airtime on 7/3/26 at 9:00 AM. New M-PESA balance is Ksh1,900.00. Transaction cost, Ksh0.00."
    ];

    for (var sms in mockSms) {
       final tx = MpesaParser.parse(sms);
       if (tx != null) {
          await _dbHelper.insertTransaction(tx);
       }
    }
    
    await _loadTransactions();
  }
  
  Future<void> _clearData() async {
     setState(() { _isLoading = true; });
     await _dbHelper.clearDatabase();
     await _loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: AppTheme.primaryAccent),
              const SizedBox(height: 20),
              Text(_statusMessage, style: const TextStyle(color: AppTheme.textSub)),
            ],
          ),
        ),
      );
    }

    final screens = [
      DashboardScreen(transactions: _transactions),
      TransactionsScreen(transactions: _transactions),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('M-Pesa Flow'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _initApp,
            tooltip: 'Sync SMS',
          ),
        ],
      ),
      body: screens[_currentIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: () {
           // Show a bottom sheet or dialog to inject mock data for testing
           showModalBottomSheet(
              context: context,
              backgroundColor: AppTheme.cardColor,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
              builder: (context) => Padding(
                 padding: const EdgeInsets.all(24.0),
                 child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                       const Text('Developer Options', style: TextStyle(color: AppTheme.textMain, fontSize: 20, fontWeight: FontWeight.bold)),
                       const SizedBox(height: 20),
                       ElevatedButton.icon(
                          onPressed: () { Navigator.pop(context); _injectMockData(); },
                          icon: const Icon(Icons.bug_report),
                          label: const Text('Inject Mock Data'),
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryAccent, foregroundColor: Colors.white),
                       ),
                       const SizedBox(height: 12),
                       ElevatedButton.icon(
                          onPressed: () { Navigator.pop(context); _clearData(); },
                          icon: const Icon(Icons.delete_forever),
                          label: const Text('Clear Database'),
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondaryAccent, foregroundColor: Colors.white),
                       ),
                    ],
                 ),
              ),
           );
        },
        backgroundColor: AppTheme.primaryAccent,
        child: const Icon(Icons.developer_mode, color: Colors.white),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: BottomNavigationBar(
          backgroundColor: AppTheme.cardColor,
          selectedItemColor: AppTheme.primaryAccent,
          unselectedItemColor: AppTheme.textSub,
          currentIndex: _currentIndex,
          showUnselectedLabels: false,
          elevation: 0,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded),
              label: 'Transactions',
            ),
          ],
        ),
      ),
    );
  }
}
