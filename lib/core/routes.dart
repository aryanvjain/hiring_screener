import 'package:flutter/material.dart';

import '../features/auth/login_screen.dart';
import '../features/candidate/candidate_home_screen.dart';
import '../features/candidate/my_projects_screen.dart';
import '../features/candidate/my_results_screen.dart';
import '../features/candidate/role_detail_screen.dart';
import '../features/company/candidate_detail_screen.dart';
import '../features/company/company_home_screen.dart';
import '../features/company/company_job_details_screen.dart';
import '../features/company/create_role_screen.dart';
import '../features/company/shortlist_screen.dart';

class AppRoutes {
  static const login = '/';

  static const companyHome = '/company-home';
  static const createRole = '/create-role';
  static const companyJobDetails = '/company-job-details';
  static const shortlist = '/shortlist';
  static const candidateDetail = '/candidate-detail';

  static const candidateHome = '/candidate-home';
  static const roleDetail = '/role-detail';
  static const myProject = '/my-project';
  static const myResults = '/my-results';

  static final Map<String, WidgetBuilder> routes = {
    login: (context) => const LoginScreen(),
    companyHome: (context) => const CompanyHomeScreen(),
    createRole: (context) => const CreateRoleScreen(),
    companyJobDetails: (context) => const CompanyJobDetailsScreen(),
    shortlist: (context) => const ShortlistScreen(),
    candidateDetail: (context) => const CandidateDetailScreen(),
    candidateHome: (context) => const CandidateHomeScreen(),
    roleDetail: (context) => const RoleDetailScreen(),
    myProject: (context) => const MyProjectsScreen(),
    myResults: (context) => const MyResultsScreen(),
  };
}