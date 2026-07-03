import 'package:flutter_test/flutter_test.dart';
import 'package:hunarlink/features/worker/presentation/screens/earnings_screen.dart';

void main() {
  test('formats Pakistan currency values correctly', () {
    expect(formatCurrency(1250.5), 'PKR 1,250.50');
    expect(formatCurrency(0), 'PKR 0.00');
  });
}
