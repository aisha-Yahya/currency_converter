import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartCurrencyConverterApp());
}

// ─── Currency Utilities ──────────────────────────────────────────────────────

String getCurrencyFlag(String currencyCode) {
  if (currencyCode.length != 3) return '🌎';
  final String countryCode = currencyCode.substring(0, 2).toUpperCase();
  if (countryCode == 'EU') return '🇪🇺'; // Euro
  if (countryCode == 'XA') return '🪙'; // CFA Franc BEAC
  if (countryCode == 'XC') return '🪙'; // East Caribbean Dollar
  if (countryCode == 'XD') return '🪙'; // Special Drawing Rights
  if (countryCode == 'XF') return '🪙'; // CFA Franc BCEAO
  if (countryCode == 'XP') return '🪙'; // CFP Franc

  // Convert A-Z to regional indicator emojis
  final int firstLetter = countryCode.codeUnitAt(0) - 0x41 + 0x1F1E6;
  final int secondLetter = countryCode.codeUnitAt(1) - 0x41 + 0x1F1E6;
  return String.fromCharCode(firstLetter) + String.fromCharCode(secondLetter);
}

// Currencies that allow manual exchange rate input
const List<String> manualRateCurrencies = ['YER', 'SYP', 'LBP', 'IRR', 'SDG'];

// ─── Localization System ─────────────────────────────────────────────────────

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appTitle': 'Smart Currency',
      'appSubtitle': 'Converter',
      'from': 'From',
      'to': 'To',
      'amount': 'Amount',
      'convert': 'Convert',
      'conversionResult': 'Conversion Result',
      'swap': 'Swap Currencies',
      'exchangeRate': 'Exchange Rate',
      'manualExchangeRate': 'Manual Exchange Rate',
      'refreshRates': 'Refresh Rates',
      'lightMode': 'Light Mode',
      'darkMode': 'Dark Mode',
      'enterAmount': 'Please enter an amount',
      'invalidNumber': 'Please enter a valid number',
      'amountGreaterThanZero': 'Amount must be greater than zero',
      'fetchError': 'Failed to fetch exchange rates. Please try again.',
      'networkError': 'Network error. Please check your internet connection.',
      'searchCurrency': 'Search currency...',
      'favoriteCurrencies': 'Favorite Currencies',
      'allCurrencies': 'All Currencies',
    },
    'ar': {
      'appTitle': 'محول العملات',
      'appSubtitle': 'الذكي',
      'from': 'من',
      'to': 'إلى',
      'amount': 'المبلغ',
      'convert': 'تحويل',
      'conversionResult': 'النتيجة',
      'swap': 'تبديل العملات',
      'exchangeRate': 'سعر الصرف',
      'manualExchangeRate': 'سعر الصرف اليدوي',
      'refreshRates': 'تحديث الأسعار',
      'lightMode': 'الوضع الفاتح',
      'darkMode': 'الوضع الداكن',
      'enterAmount': 'يرجى إدخال المبلغ',
      'invalidNumber': 'يرجى إدخال رقم صحيح',
      'amountGreaterThanZero': 'يجب أن يكون المبلغ أكبر من صفر',
      'fetchError': 'فشل في جلب أسعار الصرف. يرجى المحاولة مرة أخرى.',
      'networkError': 'خطأ في الشبكة. يرجى التحقق من اتصالك بالإنترنت.',
      'searchCurrency': 'البحث عن عملة...',
      'favoriteCurrencies': 'العملات المفضلة',
      'allCurrencies': 'جميع العملات',
    },
  };

  String get appTitle => _localizedValues[locale.languageCode]!['appTitle']!;
  String get appSubtitle =>
      _localizedValues[locale.languageCode]!['appSubtitle']!;
  String get from => _localizedValues[locale.languageCode]!['from']!;
  String get to => _localizedValues[locale.languageCode]!['to']!;
  String get amount => _localizedValues[locale.languageCode]!['amount']!;
  String get convert => _localizedValues[locale.languageCode]!['convert']!;
  String get conversionResult =>
      _localizedValues[locale.languageCode]!['conversionResult']!;
  String get swap => _localizedValues[locale.languageCode]!['swap']!;
  String get exchangeRate =>
      _localizedValues[locale.languageCode]!['exchangeRate']!;
  String get manualExchangeRate =>
      _localizedValues[locale.languageCode]!['manualExchangeRate']!;
  String get refreshRates =>
      _localizedValues[locale.languageCode]!['refreshRates']!;
  String get lightMode => _localizedValues[locale.languageCode]!['lightMode']!;
  String get darkMode => _localizedValues[locale.languageCode]!['darkMode']!;
  String get enterAmount =>
      _localizedValues[locale.languageCode]!['enterAmount']!;
  String get invalidNumber =>
      _localizedValues[locale.languageCode]!['invalidNumber']!;
  String get amountGreaterThanZero =>
      _localizedValues[locale.languageCode]!['amountGreaterThanZero']!;
  String get fetchError =>
      _localizedValues[locale.languageCode]!['fetchError']!;
  String get networkError =>
      _localizedValues[locale.languageCode]!['networkError']!;
  String get searchCurrency =>
      _localizedValues[locale.languageCode]!['searchCurrency']!;
  String get favoriteCurrencies =>
      _localizedValues[locale.languageCode]!['favoriteCurrencies']!;
  String get allCurrencies =>
      _localizedValues[locale.languageCode]!['allCurrencies']!;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

// ─── App Root ────────────────────────────────────────────────────────────────

class SmartCurrencyConverterApp extends StatefulWidget {
  const SmartCurrencyConverterApp({super.key});

  @override
  State<SmartCurrencyConverterApp> createState() =>
      _SmartCurrencyConverterAppState();
}

class _SmartCurrencyConverterAppState extends State<SmartCurrencyConverterApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Currency Converter',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,

      // ── Localization ──
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (locale, supportedLocales) {
        for (var supportedLocale in supportedLocales) {
          if (locale != null &&
              supportedLocale.languageCode == locale.languageCode) {
            return supportedLocale;
          }
        }
        return supportedLocales.first; // Default to English
      },

      // ── Themes ──
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF42A5F5),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1E1E2C),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF2A2A3C)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF42A5F5), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
        ),
      ),
      home: CurrencyConverterScreen(onToggleTheme: _toggleTheme),
    );
  }
}

// ─── Main Screen ─────────────────────────────────────────────────────────────

class CurrencyConverterScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const CurrencyConverterScreen({super.key, required this.onToggleTheme});

  @override
  State<CurrencyConverterScreen> createState() =>
      _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends State<CurrencyConverterScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _manualRateController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String _fromCurrency = 'USD';
  String _toCurrency = 'SAR';
  double? _result;
  double? _exchangeRate;
  bool _isLoading = false;
  String? _errorMessage;

  // Cache to hold rates
  Map<String, double>? _rates;
  List<String> _availableCurrencies = [];

  // Favorites
  List<String> _favoriteCurrencies = [];

  late AnimationController _animationController;
  late Animation<double> _resultAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _resultAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    );
    _loadFavorites();
    _fetchRates();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _favoriteCurrencies = prefs.getStringList('favorites') ?? [];
    });
  }

  Future<void> _toggleFavorite(String currency) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_favoriteCurrencies.contains(currency)) {
        _favoriteCurrencies.remove(currency);
      } else {
        _favoriteCurrencies.add(currency);
      }
    });
    await prefs.setStringList('favorites', _favoriteCurrencies);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _manualRateController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  bool get _isManualRateAllowed {
    return manualRateCurrencies.contains(_fromCurrency) ||
        manualRateCurrencies.contains(_toCurrency);
  }

  Future<void> _fetchRates() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(
        // Using the global open API
        Uri.parse('https://open.er-api.com/v6/latest/USD'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final Map<String, dynamic> ratesData = data['rates'];

        setState(() {
          _rates = ratesData.map(
            (key, value) => MapEntry(key, (value as num).toDouble()),
          );
          _availableCurrencies = _rates!.keys.toList()..sort();
          _updateExchangeRate();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'fetch_error';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'network_error';
        _isLoading = false;
      });
    }
  }

  void _updateExchangeRate() {
    if (_rates == null) return;

    if (_isManualRateAllowed && _manualRateController.text.isNotEmpty) {
      final manualRate = double.tryParse(_manualRateController.text);
      if (manualRate != null && manualRate > 0) {
        _exchangeRate = manualRate;
        return;
      }
    }

    final fromRate = _rates![_fromCurrency] ?? 1.0;
    final toRate = _rates![_toCurrency] ?? 1.0;

    // cross-rate calculation relative to USD base
    _exchangeRate = toRate / fromRate;
  }

  void _convert() {
    if (!_formKey.currentState!.validate()) return;
    if (_rates == null) {
      _fetchRates();
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null) return;

    _updateExchangeRate();

    setState(() {
      _result = amount * _exchangeRate!;
    });

    _animationController.reset();
    _animationController.forward();
  }

  void _swapCurrencies() {
    setState(() {
      final temp = _fromCurrency;
      _fromCurrency = _toCurrency;
      _toCurrency = temp;

      // If manually inverted, we should also invert the manual rate string if preset
      if (_manualRateController.text.isNotEmpty) {
        final rate = double.tryParse(_manualRateController.text);
        if (rate != null && rate > 0) {
          _manualRateController.text = (1 / rate).toStringAsFixed(4);
        }
      }

      _updateExchangeRate();
      _result = null;
    });
  }

  String _getErrorMessage(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_errorMessage == 'fetch_error') return l10n.fetchError;
    if (_errorMessage == 'network_error') return l10n.networkError;
    return _errorMessage ?? '';
  }

  // Custom dialog to search and pick from 150+ currencies
  Future<void> _showCurrencyPicker(
    BuildContext context,
    String currentCurrency,
    bool isFrom,
  ) async {
    if (_availableCurrencies.isEmpty) return;

    final String? selectedCurrency = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return _CurrencyPickerBottomSheet(
          currencies: _availableCurrencies,
          currentCurrency: currentCurrency,
          favoriteCurrencies: _favoriteCurrencies,
          onToggleFavorite: _toggleFavorite,
        );
      },
    );

    if (selectedCurrency != null && selectedCurrency != currentCurrency) {
      setState(() {
        if (isFrom) {
          _fromCurrency = selectedCurrency;
        } else {
          _toCurrency = selectedCurrency;
        }

        // Reset manual rate block if no longer one of the parallel currencies
        if (!_isManualRateAllowed) {
          _manualRateController.clear();
        } else {
          // Pre-fill manual rate with API value to start with
          final fromRate = _rates?[_fromCurrency] ?? 1.0;
          final toRate = _rates?[_toCurrency] ?? 1.0;
          _manualRateController.text = (toRate / fromRate).toStringAsFixed(4);
        }

        _updateExchangeRate();
        _result = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF0D0D1A), const Color(0xFF1A1A2E)]
                : [const Color(0xFFE3F2FD), const Color(0xFFF5F5F5)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(theme, isDark, l10n),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 12),
                        _buildCurrencyCard(theme, isDark, l10n),
                        const SizedBox(height: 20),
                        _buildAmountInput(theme, isDark, l10n),
                        const SizedBox(height: 8),
                        if (_isManualRateAllowed) ...[
                          _buildManualRateInput(theme, isDark, l10n),
                          const SizedBox(height: 8),
                        ],
                        if (_exchangeRate != null)
                          _buildExchangeRateInfo(theme, isDark, l10n),
                        const SizedBox(height: 20),
                        _buildConvertButton(theme, l10n),
                        const SizedBox(height: 24),
                        if (_result != null)
                          _buildResultCard(theme, isDark, l10n),
                        if (_errorMessage != null)
                          _buildErrorCard(theme, isDark),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(ThemeData theme, bool isDark, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.currency_exchange_rounded,
              color: theme.colorScheme.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.appTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  l10n.appSubtitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // Wipe manual inputs on refresh
              _manualRateController.clear();
              _fetchRates();
            },
            icon: Icon(Icons.refresh_rounded, color: theme.colorScheme.primary),
            tooltip: l10n.refreshRates,
          ),
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: theme.colorScheme.primary,
            ),
            tooltip: isDark ? l10n.lightMode : l10n.darkMode,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyCard(
    ThemeData theme,
    bool isDark,
    AppLocalizations l10n,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2C) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildCurrencySelector(
            label: l10n.from,
            value: _fromCurrency,
            icon: Icons.arrow_upward_rounded,
            iconColor: const Color(0xFFEF5350),
            onTap: () => _showCurrencyPicker(context, _fromCurrency, true),
            theme: theme,
            isDark: isDark,
          ),
          const SizedBox(height: 4),
          _buildSwapButton(theme, isDark, l10n),
          const SizedBox(height: 4),
          _buildCurrencySelector(
            label: l10n.to,
            value: _toCurrency,
            icon: Icons.arrow_downward_rounded,
            iconColor: const Color(0xFF66BB6A),
            onTap: () => _showCurrencyPicker(context, _toCurrency, false),
            theme: theme,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencySelector({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
    required ThemeData theme,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF252538) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? const Color(0xFF3A3A4E) : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      getCurrencyFlag(value),
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      value,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            if (_availableCurrencies.isEmpty && _isLoading)
              const SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: theme.colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwapButton(ThemeData theme, bool isDark, AppLocalizations l10n) {
    return Center(
      child: Tooltip(
        message: l10n.swap,
        child: GestureDetector(
          onTap: _swapCurrencies,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withValues(alpha: 0.8),
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.swap_vert_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountInput(
    ThemeData theme,
    bool isDark,
    AppLocalizations l10n,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2C) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.payments_rounded,
                  color: theme.colorScheme.primary,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Text(
                  l10n.amount,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              decoration: InputDecoration(
                hintText: '0.00',
                hintStyle: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  fontWeight: FontWeight.bold,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  child: Text(
                    getCurrencyFlag(_fromCurrency),
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 0,
                  minHeight: 0,
                ),
                suffixText: _fromCurrency,
                suffixStyle: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.enterAmount;
                }
                final number = double.tryParse(value);
                if (number == null) {
                  return l10n.invalidNumber;
                }
                if (number <= 0) {
                  return l10n.amountGreaterThanZero;
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualRateInput(
    ThemeData theme,
    bool isDark,
    AppLocalizations l10n,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2C) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.edit_note_rounded,
                  color: theme.colorScheme.primary,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Text(
                  l10n.manualExchangeRate,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _manualRateController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              onChanged: (val) {
                // Instantly update logic on typing
                setState(() {
                  _updateExchangeRate();
                  _result = null; // Blank out result since rate changed
                });
              },
              decoration: InputDecoration(
                hintText: 'e.g. 140.0',
                hintStyle: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  fontWeight: FontWeight.w600,
                ),
                prefixText: '1 $_fromCurrency = ',
                prefixStyle: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 0,
                  minHeight: 0,
                ),
                suffixText: _toCurrency,
                suffixStyle: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter the parallel market rate for accuracy',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExchangeRateInfo(
    ThemeData theme,
    bool isDark,
    AppLocalizations l10n,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: theme.colorScheme.primary.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${l10n.exchangeRate}:\n1 $_fromCurrency = ${_exchangeRate!.toStringAsFixed(4)} $_toCurrency\n(${getCurrencyFlag(_fromCurrency)} → ${getCurrencyFlag(_toCurrency)})',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConvertButton(ThemeData theme, AppLocalizations l10n) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withValues(alpha: 0.85),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : _convert,
          borderRadius: BorderRadius.circular(20),
          child: Center(
            child: _isLoading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.currency_exchange_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        l10n.convert,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard(ThemeData theme, bool isDark, AppLocalizations l10n) {
    return ScaleTransition(
      scale: _resultAnimation,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF1B3A4B), const Color(0xFF1E1E2C)]
                : [const Color(0xFFE8F5E9), const Color(0xFFF1F8E9)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.3)
                  : Colors.green.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: isDark
                      ? const Color(0xFF66BB6A)
                      : const Color(0xFF43A047),
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.conversionResult,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: isDark
                        ? const Color(0xFF81C784)
                        : const Color(0xFF2E7D32),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${getCurrencyFlag(_toCurrency)} ${_result!.toStringAsFixed(2)} $_toCurrency',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${getCurrencyFlag(_fromCurrency)} ${_amountController.text} $_fromCurrency → ${_result!.toStringAsFixed(2)} $_toCurrency',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C1B1B) : const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF4A2020) : const Color(0xFFEF9A9A),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: isDark ? const Color(0xFFEF5350) : const Color(0xFFC62828),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _getErrorMessage(context),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark
                    ? const Color(0xFFEF9A9A)
                    : const Color(0xFFC62828),
              ),
            ),
          ),
          IconButton(
            onPressed: _fetchRates,
            icon: Icon(
              Icons.refresh_rounded,
              color: isDark ? const Color(0xFFEF5350) : const Color(0xFFC62828),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Currency Picker Bottom Sheet ────────────────────────────────────────────

class _CurrencyPickerBottomSheet extends StatefulWidget {
  final List<String> currencies;
  final String currentCurrency;
  final List<String> favoriteCurrencies;
  final Function(String) onToggleFavorite;

  const _CurrencyPickerBottomSheet({
    required this.currencies,
    required this.currentCurrency,
    required this.favoriteCurrencies,
    required this.onToggleFavorite,
  });

  @override
  State<_CurrencyPickerBottomSheet> createState() =>
      _CurrencyPickerBottomSheetState();
}

class _CurrencyPickerBottomSheetState
    extends State<_CurrencyPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  late List<String> _filteredCurrencies;

  @override
  void initState() {
    super.initState();
    _filteredCurrencies = widget.currencies;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toUpperCase();
    setState(() {
      _filteredCurrencies = widget.currencies
          .where((currency) => currency.contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    final isSearching = _searchController.text.isNotEmpty;

    // Split into favorites and others if not searching, otherwise just show filtered
    final favorites = _filteredCurrencies
        .where((c) => widget.favoriteCurrencies.contains(c))
        .toList();

    // Normal list - if searching, it's everything that matches, if not searching, it's the non-favorites
    final others = isSearching
        ? _filteredCurrencies
        : _filteredCurrencies
              .where((c) => !widget.favoriteCurrencies.contains(c))
              .toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2C) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            height: 4,
            width: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchCurrency,
                prefixIcon: const Icon(Icons.search_rounded),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          // List
          Expanded(
            child: ListView(
              children: [
                if (!isSearching && favorites.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.amber,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.favoriteCurrencies,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...favorites.map((c) => _buildCurrencyTile(c, theme, true)),
                  const Divider(height: 24),
                  if (others.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      child: Text(
                        l10n.allCurrencies,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.5,
                          ),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
                ...others.map(
                  (c) => _buildCurrencyTile(
                    c,
                    theme,
                    widget.favoriteCurrencies.contains(c),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyTile(String currency, ThemeData theme, bool isFavorite) {
    final isSelected = currency == widget.currentCurrency;

    return ListTile(
      leading: Text(
        getCurrencyFlag(currency),
        style: const TextStyle(fontSize: 24),
      ),
      title: Text(
        currency,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurface,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
              color: isFavorite
                  ? Colors.amber
                  : theme.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            onPressed: () {
              // Update local state to reflect UI changes instantly
              setState(() {
                widget.onToggleFavorite(currency);
              });
            },
          ),
          if (isSelected)
            Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary)
          else
            const SizedBox(width: 24), // Maintain alignment
        ],
      ),
      onTap: () {
        Navigator.pop(context, currency);
      },
    );
  }
}
