import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BossPage extends StatefulWidget {
  const BossPage({super.key});
    @override
      State<BossPage> createState() => _BossPageState();
    }

    class _BossPageState extends State<BossPage> {
      int sinCount = 0;
      String bossImage = 'assets/bossnormal.png';
      bool isHitting = false;

      void hitBoss(bool isLeft) {
        HapticFeedback.heavyImpact();
        setState(() {
          sinCount++;
          isHitting = true;
          if(sinCount > 80){
            bossImage = 'assets/bossgethitserious.png';
          }
          else if(sinCount > 20){
            if(isLeft){
              bossImage = 'assets/bossgethit2left.png';
            }
            else{
              bossImage = 'assets/bossgethit2right.png';
            }
          }
          else{
            if(isLeft){
              bossImage = 'assets/bossgethitleft.png';
            }
            else{
              bossImage = 'assets/bossgethitright.png';
            }
          }
        });

        // 0.5秒后进入受伤状态
        Future.delayed(
          const Duration(milliseconds:500),
          (){
            if(!mounted) return;
            setState(() {
              isHitting = false;
              if(sinCount > 80){
                bossImage = 'assets/bossgethitserious.png';
              }
              else if(sinCount > 50){
                bossImage = 'assets/bossgethitfront.png';
              }
              else{
                bossImage = 'assets/bossnormal.png';
              }
            });
          },
        );
      }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('发泄模式'),
        centerTitle: true,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Text(
              '今日罪孽',
              style: TextStyle(
                fontSize: 24,
              ),
            ),

            Text(
              '$sinCount',
              style:const TextStyle(
                fontSize:50,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            AnimatedSwitcher(
              duration:
              const Duration(milliseconds:200),
              child:Image.asset(
                bossImage,
                key:ValueKey(bossImage),
                width:220,
              ),
            ),


            const SizedBox(height:40),

            Row(
              mainAxisAlignment:
              MainAxisAlignment.center,
              children:[
                GestureDetector(
                  onTap: (){
                    hitBoss(true);
                  },
                  child: Image.asset(
                    'assets/boxinggloveleft.png',
                    width:100,
                  ),
                ),

                const SizedBox(width:30),

                GestureDetector(
                  onTap: (){
                    hitBoss(false);
                  },
                  child: Image.asset(
                    'assets/boxinggloveright.png',
                    width:100,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('返回木鱼'),
            ),

          ],
        ),
      ),
    );
  }
}