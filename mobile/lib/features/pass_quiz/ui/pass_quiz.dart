import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/bloc.dart';
import 'widgets/widgets.dart';

@RoutePage()
class PassQuizPage extends StatefulWidget {
  final int cityId;

  const PassQuizPage({
    super.key,
    @PathParam('cityId') required this.cityId,
  });

  @override
  State<StatefulWidget> createState() {
    return _PassQuizPageState();
  }
}

class _PassQuizPageState extends State<PassQuizPage> {
  final PageController _pageController = PageController();
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.page!.round() != currentPage) {
        setState(() {
          currentPage = _pageController.page!.round();
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void nextPage() {
    _pageController.nextPage(
        duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
            create: (context) =>
                QuizBloc()..add(QuizLoadingEvent(cityId: widget.cityId))),
        BlocProvider(
            create: (context) => QuizResultBloc(cityId: widget.cityId)),
        BlocProvider(create: (context) => CreateRouteBloc()),
      ],
      child: KeyboardHide(
        child: Scaffold(
          body: BlocConsumer<QuizBloc, QuizState>(
            listener: (context, state) {
              if (state is QuizSuccessState) {
                BlocProvider.of<QuizResultBloc>(context)
                    .add(QuizResultInitEvent(
                  interests: state.quiz.interests,
                  quizId: state.quiz.id,
                ));
              }
            },
            builder: (context, state) {
              if (state is QuizSuccessState) {
                return SafeArea(
                  child: Column(
                    children: [
                      ProgressBar(
                          allCount: state.quiz.questions.length + 2,
                          current: currentPage),
                      Expanded(
                        child: PageView(
                          controller: _pageController,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            Start(onClick: nextPage),
                            ...buildQuestions(context, state),
                            const Interests(),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              } else if (state is QuizFailureState) {
                return const Text('Ошибка');
              }
              return const Center(
                child: CircularProgressIndicator(),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> buildQuestions(BuildContext context, QuizSuccessState state) {
    return state.quiz.questions
        .map((e) => Question(
              question: e,
              onClick: nextPage,
            ))
        .toList();
  }
}
