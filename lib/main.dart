import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/app.dart';
import 'package:taste_log/models/recipe.dart';
import 'package:taste_log/models/tag.dart';
import 'package:taste_log/models/tag_category.dart';
import 'package:taste_log/models/food_stock.dart';
import 'package:taste_log/models/cooking_record.dart';
import 'package:taste_log/providers/app_provider.dart';
import 'package:taste_log/providers/recipe_provider.dart';
import 'package:taste_log/providers/theme_provider.dart';
import 'package:taste_log/providers/timer_provider.dart';
import 'package:taste_log/providers/food_stock_provider.dart';
import 'package:taste_log/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(RecipeAdapter());
  Hive.registerAdapter(RecipeStatusAdapter());
  Hive.registerAdapter(RecipeTimerHintAdapter());
  Hive.registerAdapter(TagAdapter());
  Hive.registerAdapter(TagCategoryItemAdapter());
  Hive.registerAdapter(FoodItemAdapter());
  Hive.registerAdapter(CookingRecordAdapter());
  Hive.registerAdapter(StepImageAdapter());

  await StorageService.instance.init();

  runApp(const TasteLogApp());
}

class TasteLogApp extends StatelessWidget {
  const TasteLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadThemeMode()),
        ChangeNotifierProvider(create: (_) => RecipeProvider()),
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => FoodStockProvider()),
        ChangeNotifierProvider(create: (_) => TimerProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return ScreenUtilInit(
            designSize: const Size(375, 812),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, child) {
              return MaterialApp(
                title: '味记·TasteLog',
                debugShowCheckedModeBanner: false,
                theme: themeProvider.lightTheme,
                darkTheme: themeProvider.darkTheme,
                themeMode: themeProvider.themeMode,
                builder: (context, widget) {
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(themeProvider.textScaleFactor),
                    ),
                    child: widget!,
                  );
                },
                home: const App(),
              );
            },
          );
        },
      ),
    );
  }
}
