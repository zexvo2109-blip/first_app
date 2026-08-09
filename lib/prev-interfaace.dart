import 'package:flutter/material.dart';

void main() {
  runApp(const MuYuGameApp());
}

class MuYuGameApp extends StatelessWidget {
  const MuYuGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '木鱼解压大师',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}


class _HomePageState extends State<HomePage> {

  int count = 0;
  bool isHit = false;
  bool showHitEffect = false;

  void tapMuYu() {
    setState(() {
      count++;
      isHit = true;
      showHitEffect = true;
    });

    Future.delayed(
      const Duration(milliseconds: 100), 
      () {
        setState(() {
          isHit = false;
          showHitEffect = false;
        });
      }
    );
  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '木鱼解压大师',
        ),
        centerTitle: true,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            const Text(
              '今日功德',
              style: TextStyle(
                fontSize: 24,
              ),
            ),


            Text(
              '$count',
              style: const TextStyle(
                fontSize: 60,
                fontWeight: FontWeight.bold,
              ),
            ),


            const SizedBox(height: 40),

            if (showHitEffect)
              Image.asset(
                'assets/soundeffect1.png',
                width: 80,
              ),

            GestureDetector(
              onTap: tapMuYu,

              child: AnimatedScale(
                scale: isHit ? 0.8 : 1.0,

                duration: const Duration(
                  milliseconds: 100,
                ),

                child: Image.asset(
                  'assets/muyu.png',
                  width: 150,
                ),
              ),
            ),


            const SizedBox(height: 40),


            ElevatedButton(
              onPressed: tapMuYu,

              child: const Text(
                '敲一下',
              ),
            ),


            const SizedBox(height: 30),


            if (count >= 20)

              const Text(
                '🔥 Boss 出现！准备释放压力！',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),

          ],
        ),
      ),
    );
  }
}