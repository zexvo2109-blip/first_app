import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'bossPage.dart';
import 'package:audioplayers/audioplayers.dart';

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
  final AudioPlayer woodenFishPlayer = AudioPlayer();
  int count = 0;
  bool isHit = false;
  bool showHitEffect = false;
  bool isStickHit = false;
  bool showVirtueText = false;
  double virtueTextPosition = 0;
  double virtueTextOffsetY = -20;
  bool showMessage = false;    // message banner 是否显示
  int messageTapCount = 0;     // message 出现后继续敲了几次
  int nextMessageVirtue = 20;  // 下一个触发点
  bool showBossButton = false;
  Timer? bossButtonTimer;
  bool glow = false;
  Timer? glowTimer;
  bool showGameMessage = false;
  Widget gameMessage = const SizedBox();
  bool returnToMain = false;

  void tapMuYu() async {
  woodenFishPlayer.play(
    AssetSource('audio/woodenfishsound.mp3'),
  );
    HapticFeedback.mediumImpact();

    setState(() {
      count++;
      isHit = true;
      showHitEffect = true;
      isStickHit = true;
      showVirtueText = true;
      virtueTextPosition = 0;
      virtueTextOffsetY = -20;

      // 如果 message 正在显示
      if (showMessage) {
        messageTapCount++;

        // message 出现后继续敲 5 次
        if (messageTapCount >= 5) {
          showMessage = false;
          messageTapCount = 0;

          // 设置下一次提醒
          if (nextMessageVirtue == 20) {
            nextMessageVirtue = 50;
          } 
          else if (nextMessageVirtue == 50) {
            nextMessageVirtue = 100;
          }
          else if (nextMessageVirtue == 100) {
            nextMessageVirtue = 145;
          }
        }
      }

      // 达到功德阶段
      if (count == nextMessageVirtue) {
        showMessage = true;
        messageTapCount = 0;
      }

      if (count == 20 || count == 50 || count == 100) {
        showBossButton = true;
        glow = true;
        // 开始闪烁
        glowTimer?.cancel();
        glowTimer = Timer.periodic(
          const Duration(milliseconds: 800),
          (timer){
            if (!showBossButton) {
              timer.cancel();
              return;
            }

            setState(() {
              glow = !glow;
            });
          },
        );
        
        //bossButtonTimer?.cancel();
        bossButtonTimer = Timer(
          const Duration(seconds: 10),
          () {
            setState(() {
              showBossButton = false;
              glow = false;
            });
            glowTimer?.cancel();
          },
        );
      }
    
    });

    checkGameState();

    //for debug use
    print(
      'count=$count '
      'next=$nextMessageVirtue '
      'show=$showMessage '
      'tap=$messageTapCount',
    );

    // 木鱼敲击结束
    Future.delayed(
      const Duration(milliseconds: 150), 
      () {
        setState(() {
          isHit = false;
          showHitEffect = false;
          isStickHit = false;
        });
      }
    );

    // 功德开始上升
    Future.delayed(
      const Duration(milliseconds: 200), 
      () {
        setState(() {
          virtueTextPosition = -130;
        });
      }
    );

    // 功德消失
    Future.delayed(
      const Duration(milliseconds: 500),
      () {
        setState(() {
          showVirtueText = false;
        });
      },
    );
  }

  Future<void> showCenterMessage(
    Widget message, {
    bool backToMain = false,})
    async {
      setState(() {
        gameMessage = message;
        showGameMessage = true;
        returnToMain = backToMain;
      });
  }

  void checkGameState() {
    if (count >= 101) {
      showCenterMessage(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🙏 功德圆满！\n\n重新开始修行',
              style: TextStyle(
                fontSize: 18,
                color: const Color(0xFF1E0C04),
                //fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Color(0xFF775B4B),
                   //color: Color.fromARGB(255, 253, 244, 192),
                    blurRadius: 10,
                  ),
                ],
              ),
            )
          ],
        ),

      );
      setState(() {
        count = 0;
        showBossButton = false;
        glow = false;

        bossButtonTimer?.cancel();
        glowTimer?.cancel();
      });
      return;
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('木鱼解压大师'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                count = 0;
                showMessage = false;
                messageTapCount = 0;
                nextMessageVirtue = 20;
                showVirtueText = false;
                isHit = false;
                isStickHit = false;
                showHitEffect = false;
              });
            },
          ),
        ],
      ),

      body: Stack(
        children:[
          Positioned.fill(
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

                const SizedBox(height: 60),

                SizedBox(
                  width: 300,
                  height: 180,

                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // 左边音效
                      if (showHitEffect)
                        Positioned(
                          left: 0,
                          top: 10,

                          child: Image.asset(
                            'assets/soundeffect1.png',
                            width: 80,
                          ),
                        ),
                      
                      // 功德 + 1 字幕特效
                      if (showVirtueText)
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 600),
                            top: virtueTextPosition,
                            left: 65,
                            child: Transform.translate(
                              offset: Offset(0, virtueTextOffsetY),

                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 600),
                                opacity: virtueTextPosition < 0 ? 0 : 1,

                                child: Text(
                                  '+1 功德',
                                  style: TextStyle(
                                    fontSize: 25,
                                    color: Colors.amber,
                                    fontWeight: FontWeight.bold,

                                    shadows: [
                                      Shadow(
                                        color: Colors.orangeAccent,
                                        blurRadius: 12,
                                      ),

                                      Shadow(
                                        color: Colors.yellowAccent,
                                        blurRadius: 30,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          ),

                      // 木鱼
                      GestureDetector(
                        onTap: tapMuYu,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [

                            // 木鱼
                            AnimatedScale(
                              scale: isHit ? 0.8 : 1.0,

                              duration: const Duration(
                                milliseconds: 100,
                              ),

                              child: Image.asset(
                                'assets/muyu.png',
                                width: 150,
                              ),
                            ),

                            Positioned(
                              left: 60,
                              top: -5,
                              child: AnimatedRotation(
                                turns: isStickHit ? -0.05 : 0.12,
                                duration: const Duration(
                                  milliseconds: 150,
                                ),

                                child: Image.asset(
                                  'assets/muyuhitter.png',
                                  width: 180,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 右边音效
                      if (showHitEffect)
                      Positioned(
                          right: 80,
                          top: -30,

                          child: Image.asset(
                            'assets/soundeffect2.png',
                            width: 80,
                          ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
                
                AnimatedContainer(
                  duration: const Duration(milliseconds: 800),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: showBossButton && glow
                      ? [
                          BoxShadow(
                            color: const Color.fromARGB(255, 255, 199, 195).withOpacity(0.8),
                            blurRadius: 20,
                            spreadRadius: 8,
                          )
                        ]
                      : [],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                        showBossButton
                        ? const Color.fromARGB(255, 255, 98, 86)
                        : const Color.fromARGB(255, 255, 240, 219),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () async {
                     if (showBossButton) {
                        final result = await Navigator.push<int>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BossPage(currentVirtue: count,),
                          ),
                        );

                        if (result != null) {
                          if (result == 100) {

                            showCenterMessage(
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    '😈 罪孽深重！\n\n重新开始修行',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Color.fromARGB(255, 152, 27, 18),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );

                            setState(() {
                              count = 0;
                            });

                          } else {

                            setState(() {
                              count -= result;
                            });

                            checkGameState();

                          }
                        }
                        
                      } else {
                        tapMuYu();
                      }
                    },

                    child: Text(
                      showBossButton
                        ? '去造孽'
                        : '敲一下',
                      style: TextStyle(
                        color: showBossButton
                          ? Colors.white
                          : const Color.fromARGB(255, 113, 71, 9),
                        fontSize: 18,
                        fontWeight: showBossButton
                          ? FontWeight.bold
                          : FontWeight.normal,
                        shadows: showBossButton
                          ? [
                              const Shadow(
                                color: Colors.red,
                                blurRadius: 15,
                              ),
                            ]
                          : [],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

              ]
            ),
          ),
              
          // Message 浮层
          if(showMessage)
            Positioned(
              top:0,
              left:0,
              right:0,
              child:Stack(
                alignment:Alignment.center,
                children:[
                  Image.asset(
                    'assets/message.png',
                    width:250,
                  ),

                  Transform.translate(
                    offset: const Offset(0, 6),
                    child: const Text(
                      '已经积攒功德\n来打老板发泄吧！',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize:18,
                        fontWeight:FontWeight.bold,
                        color:Colors.brown,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (showGameMessage)
            Container(
              color: Colors.black54,
              alignment: Alignment.center,

              child: Container(
                width: 230,
                height: 230,
                padding: const EdgeInsets.all(25),

                decoration: BoxDecoration(
                  color: const Color.fromARGB(221, 255, 234, 221),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    gameMessage,
                    const SizedBox(height: 25),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          showGameMessage = false;
                        });
                      },
                      child: const Text("返回木鱼"),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );

    
  }
}