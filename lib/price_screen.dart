import 'package:flutter/material.dart';
import 'coin_data.dart';
import 'dart:convert';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/cupertino.dart';
String firstcoinvalue='?';
String secondcoinvalue='?';
String thirdcoinvalue='?';
String btc='1 BTC =';
String eth='1 ETH =';
String ltc='1 LTC =';
String selectedcurrency='USD';
final coins=currenciesList.join(',');
const apikey='f4670ef7e063133d9f1742aa19525fba2b4dda9ed4d5319bd8f50594967568e0';
final url='https://min-api.cryptocompare.com/data/pricemulti?fsyms=BTC,ETH,LTC&tsyms=$coins';
class PriceScreen extends StatefulWidget {
  @override
  _PriceScreenState createState() => _PriceScreenState();
}
class _PriceScreenState extends State<PriceScreen> {
  bool isLoading=true;
  @override
  void initState() {
    super.initState();

    fetchdata(selectedcurrency); // Call your API fetch function
  }

  Future<void> fetchdata(String value) async {
    setState(() {
      isLoading=true;
    });
    final response = await http.get(
      Uri.parse(url),
      headers: {'authorization': 'Apikey $apikey'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        selectedcurrency = value;
        firstcoinvalue = data['BTC'][value].toString();
        secondcoinvalue=data['ETH'][value].toString();
        thirdcoinvalue=data['LTC'][value].toString();
        isLoading=false;
      });
    } else {
      print("Error code: ${response.statusCode}");
      isLoading=false;
    }
  }
  DropdownButton<String> android() {
    List<DropdownMenuItem<String>> items = [];
    for (String currency in currenciesList) {
      var newitem = DropdownMenuItem(child: Text(currency), value: currency);
      items.add(newitem);
    }
    return DropdownButton(
      items: items,
      value: selectedcurrency,
      onChanged: (String? value) {
        if (value != null) {
         fetchdata(value); // Call your function here
        }
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('🤑 Coin Ticker'),
      ),
      body: Stack(
        children: [
          // Main UI
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.fromLTRB(18.0, 18.0, 18.0, 0),
                child: card(cointype: btc, coinvalue: firstcoinvalue),
              ),
              SizedBox(height: 20.0),
              Padding(
                padding: EdgeInsets.fromLTRB(18.0, 18.0, 18.0, 0),
                child: card(cointype: eth, coinvalue: secondcoinvalue),
              ),
              SizedBox(height: 20.0),
              Padding(
                padding: EdgeInsets.fromLTRB(18.0, 18.0, 18.0, 0),
                child: card(cointype: ltc, coinvalue: thirdcoinvalue),
              ),
              Spacer(),
              Container(
                height: 150.0,
                alignment: Alignment.center,
                padding: EdgeInsets.only(bottom: 30.0),
                color: Colors.lightBlue,
                child: android(),
              ),
            ],
          ),

          // Spinner overlay
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.3), // Optional background dim
              child: Center(
                child: SpinKitFadingCircle(
                  color: Colors.black,
                  size: 50.0,
                ),
              ),
            ),
        ],
      ),
    );

  }
}

class card extends StatelessWidget {
  final coinvalue,cointype;
  const card({
    this.coinvalue,this.cointype
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.lightBlueAccent,
      elevation: 10.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 15.0, horizontal: 28.0),
        child: Text(
          '$cointype = $coinvalue $selectedcurrency',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20.0,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
