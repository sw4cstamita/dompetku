import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/color_constant.dart';
import 'cubit/transaction_cubit.dart';
import 'cubit/budget_cubit.dart';
import 'cubit/summary_cubit.dart';
import 'routes/route_builder.dart';
import 'routes/route_path.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TransactionCubit>(create: (_) => TransactionCubit()),
        BlocProvider<BudgetCubit>(create: (_) => BudgetCubit()),
        BlocProvider<SummaryCubit>(create: (_) => SummaryCubit()),
      ],
      child: MaterialApp(
        title: 'DompetKu',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: ColorConstant.backgroundLight,
          textTheme: GoogleFonts.plusJakartaSansTextTheme(),
          colorScheme: ColorScheme.fromSeed(
            seedColor: ColorConstant.primary,
            primary: ColorConstant.primary,
            secondary: ColorConstant.secondary,
          ),
          useMaterial3: true,
        ),
        initialRoute: RoutePath.splash,
        onGenerateRoute: RouteBuilder.generateRoute,
      ),
    );
  }
}
