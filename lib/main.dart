import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart'; // thêm thư viện hàm tính toán tại đây (math_expressions). 

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF171717), // Nền tối sâu hơn 
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = "0"; // 
  bool _isEquationFinished = false;

  void _onPressed(String text) {
    setState(() {
      if (text == "C") {
        // Xóa toàn bộ
        _display = "0";
        _isEquationFinished = false;
      } else if (text == " ⌫ ") {
        // Xóa từng ký tự
        if (_display.length > 1) {
          _display = _display.substring(0, _display.length - 1);
        } else {
          _display = "0";
        }
      } else if (text == "=") {
        // Gọi hàm tính toán
        _calculate();
      } else {
        // Xử lý khi nhấn số hoặc phép tính
        if (_isEquationFinished) {
          if (["+", "-", "×", "÷"].contains(text)) {
            _display += text;
          } else {
            _display = text;
          }
          _isEquationFinished = false;
        } else {
          if (_display == "0" && text != ",") {
            _display = text;
          } else {
            _display += text;
          }
        }
      }
    });
  }

  void _calculate() {
    try {
      String expression = _display;
      // Chuyển đổi các ký hiệu trên UI thành ký hiệu chuẩn để thư viện tính toán được
      expression = expression.replaceAll("×", "*");
      expression = expression.replaceAll("÷", "/");
      expression = expression.replaceAll(",", "."); 

      Parser p = Parser();
      Expression exp = p.parse(expression);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      setState(() {
        // Định dạng lại kết quả: loại bỏ ".0" nếu là số nguyên
        if (eval % 1 == 0) {
          _display = eval.toInt().toString();
        } else {
          _display = eval.toString();
        }
        // Chuyển dấu "." thành dấu "," theo giao diện ban đầu
        _display = _display.replaceAll(".", ",");
        _isEquationFinished = true;
      });
    } catch (e) {
      setState(() {
        _display = "Lỗi";
        _isEquationFinished = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "222480210201 tranquocbao", // Đã đổi tên và MSSV 
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Colors.grey,
          ),
        ),
      ),
      body: Column(
        children: [
          // Khu vực hiển thị kết quả
          Expanded(
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Text(
                _display,
                style: const TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.w300,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          // Bàn phím nút bấm
          _buildMinimalKeyboard(), // 
          const SizedBox(height: 20), // Tạo khoảng cách dưới cùng
        ],
      ),
    );
  }

  Widget _buildMinimalKeyboard() {
    return Column(
      children: [
        // Hàng 1
        _buildRow(["0", "C", ",", " ⌫ "]), // 
        // Hàng 2
        _buildRow(["7", "8", "9", "÷"]), // 
        // Hàng 3
        _buildRow(["4", "5", "6", "×"]), // 
        // Hàng 4
        _buildRow(["1", "2", "3", "-"]), // 
        // Hàng 5
        Row(
          children: [
            Expanded(
              flex: 3, // Nút =
              child: _buildButton("=", isSpecial: true), // 
            ),
            Expanded(
              flex: 1, // Nút + 
              child: _buildButton("+"), // 
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRow(List<String> texts) {
    return Row(
      children: texts
          .map((text) => Expanded(child: _buildButton(text))) // 
          .toList(),
    );
  }

  Widget _buildButton(String text, {bool isSpecial = false}) {
    // Thiết lập màu
    Color bgColor;
    Color textColor = Colors.white;

    if (text == "=") {
      bgColor = const Color(0xFF76C7FF); // set màu nền
      textColor = Colors.black;
    } else if (["0", ","].contains(text)) {
      bgColor = const Color(0xFF2D2D2D); // Màu xám
    } else if (["÷", "×", "-", "+", "C", " ⌫ "].contains(text)) {
      bgColor = const Color(0xFF323232); // Màu nền
    } else {
      bgColor = const Color(0xFF3B3B3B); // Màu nền
    }

    return Container(
      height: 80,
      padding: const EdgeInsets.all(3),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
        onPressed: () => _onPressed(text), // 
        child: Text(
          text,
          style: TextStyle(
            fontSize: isSpecial ? 28 : 22,
            fontWeight: isSpecial ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}