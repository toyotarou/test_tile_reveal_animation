import 'package:flutter/material.dart';

import 'tile_reveal_overlay.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tile Splash Reveal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: false),
      themeMode: ThemeMode.dark,
      // 起動時はスプラッシュページ
      home: const SplashRevealPage(),
    );
  }
}

/// アプリ起動時にだけ使うページ
class SplashRevealPage extends StatelessWidget {
  const SplashRevealPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TileRevealOverlay(
      child: const HomePage(),
      onCompleted: () {
        // 演出が終わったらホームへ遷移
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomePage()));
      },
    );
  }
}

/// ダミーのホーム画面
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Text(
          'HOME',
          style: Theme.of(
            context,
          ).textTheme.displayMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 4),
        ),
      ),
    );
  }
}
