import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

class FloatingText {
  FloatingText({
    required this.text,
    required this.isLeft,
    required this.id,
  });

  final String text;
  final bool isLeft;
  final int id;
}

class BossPage extends StatefulWidget {
  const BossPage({
    super.key, 
    required this.currentVirtue,
  });

  final int currentVirtue;

  @override
  State<BossPage> createState() => _BossPageState();
}

class _BossPageState extends State<BossPage>
  with TickerProviderStateMixin {
    final AudioPlayer punchPlayer = AudioPlayer();
    int sinCount = 0;
    String bossImage = 'assets/bossnormal.png';
    AnimationController? leftPunchController;
    AnimationController? rightPunchController;
    bool showHitEffect = false;
    List<FloatingText> floatingTexts = [];
    
    @override
    void initState() {
      super.initState();
      leftPunchController = AnimationController(
        duration: const Duration(milliseconds:300),
        vsync: this,
      );
      rightPunchController = AnimationController(
        duration: const Duration(milliseconds:300),
        vsync: this,
      );
    }

    @override
    void dispose() {
      leftPunchController?.dispose();
      rightPunchController?.dispose();
      punchPlayer.dispose();
      super.dispose();
    }

    void addFloatingText(
      String text,
      bool isLeft,
    ) {
      final id = DateTime.now().microsecondsSinceEpoch;

      setState(() {
        floatingTexts.add(
          FloatingText(
            text: text,
            isLeft: isLeft,
            id: id,
          ),
        );
      });

      Future.delayed(
        const Duration(milliseconds: 900),
        () {
          if (!mounted) return;

          setState(() {
            floatingTexts.removeWhere(
              (e) => e.id == id,
            );
          });
        },
      );
    }

    Future<void> hitBoss(
      bool isLeft,
    ) async {
      await punchPlayer.stop();

      await punchPlayer.play(
        AssetSource('audio/punchsound.mp3'),
      );

      HapticFeedback.heavyImpact();
      AnimationController controller =
        isLeft
        ? leftPunchController!
        : rightPunchController!;

      setState(() {
        sinCount++;
        showHitEffect = true;
      });

      if (sinCount >= 100) {
        Navigator.pop(context, 100);
        return;
      }

      addFloatingText('功德-1', false);
      addFloatingText('罪孽+1', true);

      // 老板受击状态
      setState(() {
        if (sinCount >= 51) {
          bossImage = isLeft
              ? 'assets/bossgethitseriousleft.png'
              : 'assets/bossgethitseriousright.png';
        } else if (sinCount >= 21) {
          bossImage = isLeft
              ? 'assets/bossgethit2left.png'
              : 'assets/bossgethit2right.png';
        } else {
          bossImage = isLeft
              ? 'assets/bossgethitleft.png'
              : 'assets/bossgethitright.png';
        }
      });

      await controller.forward();

      await Future.delayed(
        const Duration(milliseconds:100),
        () {
          setState(() {
            showHitEffect = false;
          });
        }
      );

      // 拳头回来
      await controller.reverse();
      
      // 停止攻击后的老板状态
      setState(() {
        if (sinCount == 0) {
          bossImage = 'assets/bossnormal.png';
        } else if (sinCount <= 50) {
          bossImage = 'assets/bossgethitfront.png';
        } else {
          bossImage = 'assets/bossgethitserious.png';
        }
      });
    }

    Widget buildPunch(bool isLeft, AnimationController controller,) {
      return AnimatedBuilder(
        animation: controller,
        builder: (context, child){
          double x = 0;
          double y = 0;
          if(isLeft){
            // 左拳往右上
            x = controller.value * 30;
            y = -controller.value * 160;
          }
          else{
            // 右拳往左上
            x = -controller.value * 30;
            y = -controller.value * 160;
          }

          return Transform.translate(
            offset: Offset(x,y),
            child: child,
          );
        },

        child: GestureDetector(
          onTap: (){
            hitBoss(isLeft);
          },

          child: Image.asset(
            isLeft
            ? 'assets/boxinggloveleft.png'
            : 'assets/boxinggloveright.png',
            width:100,
          ),
        ),
      );
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title:
          const Text('发泄模式'),
          centerTitle:true,
        ),

        body:Center(
          child:Column(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children:[
              const Text(
                '今日罪孽',
                style:TextStyle(
                  fontSize:24,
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

              const SizedBox(height:30),

              SizedBox(
                width: 380,
                height: 260,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [

                    AnimatedSwitcher(
                      duration:
                      const Duration(milliseconds:200),
                      child:Image.asset(
                        bossImage,
                        key:ValueKey(bossImage),
                        width:220,
                      ),
                    ),

                    // 左边音效
                    if (showHitEffect)
                      Positioned(
                        left: 30,
                        top: 10,

                        child: Image.asset(
                          'assets/hiteffect2.png',
                          width: 80,
                        ),
                      ),

                    // 右边音效
                    if (showHitEffect)
                      Positioned(
                          right: 30,
                          top: 20,

                          child: Image.asset(
                            'assets/hiteffect1.png',
                            width: 80,
                          ),
                      ),
                      
                    // // 功德 - 1 字幕特效
                    // if (showVirtueText)
                    //   AnimatedPositioned(
                    //     duration: const Duration(milliseconds: 600),
                    //       top: virtueTextPosition,
                    //       right: 60,
                    //       child: Transform.translate(
                    //       offset: Offset(0, virtueTextOffsetY),

                    //         child: AnimatedOpacity(
                    //           duration: const Duration(milliseconds: 600),
                    //             opacity: virtueOpacity,

                    //           child: Text(
                    //             '功德-1',
                    //             style: TextStyle(
                    //               fontSize: 25,
                    //               color: const Color.fromARGB(255, 162, 4, 4),
                    //               fontWeight: FontWeight.bold,

                    //               shadows: [
                    //                 Shadow(
                    //                   color: const Color.fromRGBO(247, 137, 137, 1),
                    //                   blurRadius: 12,
                    //                 ),

                    //                 Shadow(
                    //                   color: const Color.fromARGB(255, 255, 208, 208),
                    //                   blurRadius: 30,
                    //                 ),
                    //               ],
                    //             ),
                    //           ),
                    //         ),
                    //       )
                    //     ),
                    
                    // // 罪孽 + 1 字幕特效
                    // if (showVirtueText)
                    //   AnimatedPositioned(
                    //     duration: const Duration(milliseconds: 600),
                    //       top: virtueTextPosition,
                    //       left: 60,
                    //       child: Transform.translate(
                    //       offset: Offset(0, virtueTextOffsetY),

                    //         child: AnimatedOpacity(
                    //           duration: const Duration(milliseconds: 600),
                    //             opacity: virtueOpacity,

                    //           child: Text(
                    //             '罪孽+1',
                    //             style: TextStyle(
                    //               fontSize: 25,
                    //               color: const Color.fromARGB(255, 162, 4, 4),
                    //               fontWeight: FontWeight.bold,

                    //               shadows: [
                    //                 Shadow(
                    //                   color: const Color.fromRGBO(247, 137, 137, 1),
                    //                   blurRadius: 12,
                    //                 ),

                    //                 Shadow(
                    //                   color: const Color.fromARGB(255, 255, 208, 208),
                    //                   blurRadius: 30,
                    //                 ),
                    //               ],
                    //             ),
                    //           ),
                    //         ),
                    //       )
                    //     ),
                    ...floatingTexts.map((item) {
                      return TweenAnimationBuilder<double>(
                        key: ValueKey(item.id),
                        tween: Tween(
                          begin: 0,
                          end: 1,
                        ),
                        duration: const Duration(milliseconds: 800),
                        child: null,
                        builder: (context, value, child) {
                          return Positioned(
                            top: 40 - value * 120,
                            left: item.isLeft ? 50 : null,
                            right: item.isLeft ? null : 50,
                            child: Opacity(
                              opacity: 1 - value,
                              child: Text(
                                item.text,
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                  color: item.text.contains('功德')
                                      ? const Color.fromARGB(255, 162, 4, 4)
                                      : const Color.fromARGB(255, 162, 4, 4),
                                  shadows: const [
                                    Shadow(
                                      color: const Color.fromRGBO(247, 137, 137, 1),
                                      blurRadius: 12,
                                    ),

                                    Shadow(
                                      color: const Color.fromARGB(255, 255, 208, 208),
                                      blurRadius: 30,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ]
                ),
              ),

              const SizedBox(height:40),

              Row(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children:[
                  buildPunch(true,leftPunchController!),
                  const SizedBox(width:30),
                  buildPunch(false, rightPunchController!),
                ],
              ),

              const SizedBox(height:30),

                ElevatedButton(
                  onPressed:(){
                    Navigator.pop(context, sinCount);
                  },
                  child:
                    const Text('返回木鱼'),
                ),
            ]
          ),
        ),
      );
    }
  }