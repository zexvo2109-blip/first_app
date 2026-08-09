import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


class BossPage extends StatefulWidget {
  const BossPage({super.key});
  @override
  State<BossPage> createState() => _BossPageState();
}



class _BossPageState extends State<BossPage>
  with TickerProviderStateMixin {
    int sinCount = 0;
    String bossImage = 'assets/bossnormal.png';
    AnimationController? leftPunchController;
    AnimationController? rightPunchController;
    bool showHitEffect = false;
    bool showVirtueText = false;
    double virtueTextPosition = 0;
    double virtueTextOffsetY = -20;
    double virtueOpacity = 0;
    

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
      super.dispose();
    }

    Future<void> hitBoss(
      bool isLeft,
    ) async {
      HapticFeedback.heavyImpact();
      AnimationController controller =
        isLeft
        ? leftPunchController!
        : rightPunchController!;
      setState(() {
        sinCount++;
        showHitEffect = true;
        showVirtueText = true;
        virtueTextPosition = 0;
        virtueTextOffsetY = -20;
        virtueOpacity = 1;
      });

      await controller.forward();

      // 老板受击状态
      setState(() {
        if(sinCount > 80){
          bossImage = 'assets/bossgethitserious.png';
        }
        else if(sinCount > 50){
          bossImage = 'assets/bossgethitfront.png';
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

      await Future.delayed(
        const Duration(milliseconds:100),
        () {
          setState(() {
            showHitEffect = false;
          });
        }
      );

      // 功德开始上升
      Future.delayed(
        const Duration(milliseconds: 200), 
        () {
          setState(() {
            virtueTextPosition = -130;
            virtueOpacity = 0;
          });
        }
      );

      // 功德消失
      Future.delayed(
        const Duration(milliseconds: 500),
        () {
          if (!mounted) return;
          setState(() {
            showVirtueText = false;
          });
        },
      );

      // 拳头回来
      await controller.reverse();
      
      // 停止攻击后的老板状态
      setState(() {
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
                        left: 0,
                        top: 10,

                        child: Image.asset(
                          'assets/soundeffect1.png',
                          width: 80,
                        ),
                      ),
                      
                    // 功德 - 1 字幕特效
                    if (showVirtueText)
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 600),
                          top: virtueTextPosition,
                          right: 60,
                          child: Transform.translate(
                          offset: Offset(0, virtueTextOffsetY),

                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 600),
                                opacity: virtueOpacity,

                              child: Text(
                                '功德-1',
                                style: TextStyle(
                                  fontSize: 25,
                                  color: const Color.fromARGB(255, 162, 4, 4),
                                  fontWeight: FontWeight.bold,

                                  shadows: [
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
                          )
                        ),
                    
                    // 罪孽 + 1 字幕特效
                    if (showVirtueText)
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 600),
                          top: virtueTextPosition,
                          left: 60,
                          child: Transform.translate(
                          offset: Offset(0, virtueTextOffsetY),

                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 600),
                                opacity: virtueOpacity,

                              child: Text(
                                '罪孽+1',
                                style: TextStyle(
                                  fontSize: 25,
                                  color: const Color.fromARGB(255, 162, 4, 4),
                                  fontWeight: FontWeight.bold,

                                  shadows: [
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
                          )
                        ),
             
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
                    Navigator.pop(context);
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