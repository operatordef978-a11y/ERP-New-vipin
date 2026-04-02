import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/colors.dart';
import '../shared/widgets/app_top_bar.dart';
import '../shared/widgets/widgets.dart';

class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.warmWhite,
        body: Column(
          children: [
            AppTopBar(
              title: 'Notices',
              showBack: true,
              onBack: () => context.pop(),
              showNotification: false,
            ),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  NoticeItem(
                    title: 'Annual Sports Meet',
                    content:
                        'Registrations are now open for all track and field events. Please contact your class teacher before October 10th to participate.',
                    date: 'Oct 2',
                    onTap: () => _navigateToDetail(
                      context,
                      'Annual Sports Meet',
                      'Registrations are now open for all track and field events. Please contact your class teacher before October 10th to participate.',
                      'Oct 2',
                    ),
                  ),
                  NoticeItem(
                    title: 'Diwali Holidays',
                    content:
                        'School will remain closed from Oct 22 to Oct 26 on account of Diwali. Normal classes resume on Oct 27.',
                    date: 'Sep 28',
                    onTap: () => _navigateToDetail(
                      context,
                      'Diwali Holidays',
                      'School will remain closed from Oct 22 to Oct 26 on account of Diwali. Normal classes resume on Oct 27.',
                      'Sep 28',
                    ),
                  ),
                  NoticeItem(
                    title: 'Fees Due Reminder',
                    content:
                        'This is a gentle reminder that Q3 Tuition Fees and Bus Fees are due by next week. Please pay promptly to avoid late fines.',
                    date: 'Sep 25',
                    onTap: () => _navigateToDetail(
                      context,
                      'Fees Due Reminder',
                      'This is a gentle reminder that Q3 Tuition Fees and Bus Fees are due by next week. Please pay promptly to avoid late fines.',
                      'Sep 25',
                    ),
                  ),
                  NoticeItem(
                    title: 'Parent-Teacher Meeting',
                    content:
                        'The upcoming PTM is scheduled for Saturday, 10th Sep from 10:00 AM to 12:30 PM. Parents are requested to attend.',
                    date: 'Sep 05',
                    onTap: () => _navigateToDetail(
                      context,
                      'Parent-Teacher Meeting',
                      'The upcoming PTM is scheduled for Saturday, 10th Sep from 10:00 AM to 12:30 PM. Parents are requested to attend.',
                      'Sep 05',
                    ),
                  ),
                  NoticeItem(
                    title: 'Science Fair 2023',
                    content:
                        'Students interested in participating in the Inter-school Science Fair should submit their project proposals to the Science club.',
                    date: 'Aug 20',
                    onTap: () => _navigateToDetail(
                      context,
                      'Science Fair 2023',
                      'Students interested in participating in the Inter-school Science Fair should submit their project proposals to the Science club.',
                      'Aug 20',
                    ),
                  ),
                  SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToDetail(
    BuildContext context,
    String title,
    String content,
    String date,
  ) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            NoticeDetailScreen(title: title, content: content, date: date),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }
}
