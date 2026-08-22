import '../models/stock.dart';
import '../models/user.dart';
import '../models/holding.dart';
import '../models/market_index.dart';

class MockData {
  static const User demoUser = User(
    id: 'user_1',
    name: 'Alex Sharma',
    email: 'alex@example.com',
  );

  static const List<Stock> stocks = [
    Stock(
      symbol: 'RELIANCE',
      name: 'Reliance Industries Ltd',
      currentPrice: 2450.75,
      change: 45.20,
      changePercentage: 1.88,
      priceHistory: [2400, 2410, 2405, 2420, 2440, 2450, 2450.75],
      description: 'Energy, petrochemicals, natural gas, retail, telecommunications, mass media, and textiles.',
      sector: 'Energy & Telecommunications',
    ),
    Stock(
      symbol: 'TCS',
      name: 'Tata Consultancy Services',
      currentPrice: 3820.50,
      change: -12.30,
      changePercentage: -0.32,
      priceHistory: [3850, 3840, 3860, 3830, 3825, 3820, 3820.50],
      description: 'Information technology (IT) services and consulting company.',
      sector: 'Information Technology',
    ),
    Stock(
      symbol: 'INFY',
      name: 'Infosys Limited',
      currentPrice: 1540.20,
      change: 15.80,
      changePercentage: 1.04,
      priceHistory: [1520, 1525, 1515, 1530, 1535, 1540, 1540.20],
      description: 'Business consulting, information technology and outsourcing services.',
      sector: 'Information Technology',
    ),
    Stock(
      symbol: 'HDFCBANK',
      name: 'HDFC Bank Limited',
      currentPrice: 1620.45,
      change: 8.90,
      changePercentage: 0.55,
      priceHistory: [1610, 1615, 1612, 1618, 1615, 1620, 1620.45],
      description: 'Banking and financial services company.',
      sector: 'Banking',
    ),
    Stock(
      symbol: 'ICICIBANK',
      name: 'ICICI Bank Limited',
      currentPrice: 980.30,
      change: 5.40,
      changePercentage: 0.55,
      priceHistory: [970, 975, 978, 972, 976, 980, 980.30],
      description: 'Multinational banking and financial services company.',
      sector: 'Banking',
    ),
    Stock(
      symbol: 'SBIN',
      name: 'State Bank of India',
      currentPrice: 585.60,
      change: -2.15,
      changePercentage: -0.37,
      priceHistory: [590, 588, 592, 587, 586, 584, 585.60],
      description: 'Public sector banking and financial services statutory body.',
      sector: 'Banking',
    ),
    Stock(
      symbol: 'ITC',
      name: 'ITC Limited',
      currentPrice: 440.15,
      change: 3.25,
      changePercentage: 0.74,
      priceHistory: [435, 436, 438, 437, 439, 440, 440.15],
      description: 'Conglomerate with businesses in FMCG, Hotels, Software, Packaging, Paperboards, Specialty Papers and Agribusiness.',
      sector: 'FMCG',
    ),
    Stock(
      symbol: 'WIPRO',
      name: 'Wipro Limited',
      currentPrice: 420.80,
      change: -4.50,
      changePercentage: -1.06,
      priceHistory: [428, 426, 427, 425, 423, 421, 420.80],
      description: 'Information technology, consulting and business process services.',
      sector: 'Information Technology',
    ),
    Stock(
      symbol: 'AXISBANK',
      name: 'Axis Bank Limited',
      currentPrice: 1045.70,
      change: 12.60,
      changePercentage: 1.22,
      priceHistory: [1030, 1035, 1032, 1038, 1040, 1042, 1045.70],
      description: 'Private sector bank in India.',
      sector: 'Banking',
    ),
    Stock(
      symbol: 'MARUTI',
      name: 'Maruti Suzuki India Ltd',
      currentPrice: 10250.00,
      change: 150.00,
      changePercentage: 1.49,
      priceHistory: [10000, 10100, 10050, 10150, 10200, 10220, 10250],
      description: 'Automobile manufacturer.',
      sector: 'Automotive',
    ),
  ];

  static final List<Holding> holdings = [
    Holding(
      stock: stocks[0], // RELIANCE
      quantity: 10,
      averageBuyPrice: 2300.00,
    ),
    Holding(
      stock: stocks[3], // HDFCBANK
      quantity: 25,
      averageBuyPrice: 1550.00,
    ),
    Holding(
      stock: stocks[6], // ITC
      quantity: 100,
      averageBuyPrice: 380.00,
    ),
  ];

  static const List<MarketIndex> indices = [
    MarketIndex(
      name: 'NIFTY 50',
      value: 19680.50,
      change: 120.30,
      changePercentage: 0.61,
    ),
    MarketIndex(
      name: 'SENSEX',
      value: 66250.20,
      change: 350.15,
      changePercentage: 0.53,
    ),
    MarketIndex(
      name: 'NIFTY BANK',
      value: 45200.00,
      change: -50.40,
      changePercentage: -0.11,
    ),
  ];
}
