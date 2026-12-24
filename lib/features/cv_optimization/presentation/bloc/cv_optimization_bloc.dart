import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/repositories/cv_optimization_repository.dart';
import 'cv_optimization_event.dart';
import 'cv_optimization_state.dart';

class CvOptimizationBloc extends Bloc<CvOptimizationEvent, CvOptimizationState> {
  final CvOptimizationRepository repository;

  CvOptimizationBloc({required this.repository}) : super(CvOptimizationInitial()) {
    on<LoadOptimizations>(_onLoadOptimizations);
    on<LoadOptimizationsForJob>(_onLoadOptimizationsForJob);
    on<CreateOptimization>(_onCreateOptimization);
    on<GeneratePdf>(_onGeneratePdf);
    on<PollPdfStatus>(_onPollPdfStatus);
    on<DeleteOptimization>(_onDeleteOptimization);
    on<LoadSubscriptionPlans>(_onLoadSubscriptionPlans);
    on<InitiatePayment>(_onInitiatePayment);
    on<CheckPaymentStatus>(_onCheckPaymentStatus);
  }

  Future<void> _onLoadOptimizations(
      LoadOptimizations event, Emitter<CvOptimizationState> emit) async {
    emit(CvOptimizationLoading());
    try {
      final optimizations = await repository.getOptimizations();
      emit(CvOptimizationsLoaded(optimizations));
    } catch (e) {
      emit(CvOptimizationError(_readable(e)));
    }
  }

  Future<void> _onLoadOptimizationsForJob(
      LoadOptimizationsForJob event, Emitter<CvOptimizationState> emit) async {
    if (!event.silent || state is! CvOptimizationsLoaded) emit(CvOptimizationLoading());
    try {
      final optimizations = await repository.getOptimizationsForJob(event.jobId);
      emit(CvOptimizationsLoaded(optimizations));
    } catch (e) {
      emit(CvOptimizationError(_readable(e)));
    }
  }

  Future<void> _onCreateOptimization(
      CreateOptimization event, Emitter<CvOptimizationState> emit) async {
    final current = state is CvOptimizationsLoaded
        ? (state as CvOptimizationsLoaded).optimizations
        : <dynamic>[];
    emit(CvOptimizationActionLoading(optimizations: List.from(current)));
    try {
      final optimization = await repository.createOptimization(
        jobId: event.jobId,
        candidateId: event.candidateId,
        refinementInstruction: event.refinementInstruction,
      );
      emit(CvOptimizationCreated(optimization));
    } on FeatureLockedException catch (e) {
      emit(CvOptimizationLocked(e.message, retry: event, optimizations: List.from(current)));
    } catch (e) {
      emit(CvOptimizationError(_readable(e), optimizations: List.from(current)));
    }
  }

  Future<void> _onGeneratePdf(
      GeneratePdf event, Emitter<CvOptimizationState> emit) async {
    try {
      final optimization = await repository.generatePdf(event.optimizationId);
      emit(CvOptimizationPdfGenerating(optimization));
    } catch (e) {
      emit(CvOptimizationError(_readable(e)));
    }
  }

  Future<void> _onPollPdfStatus(
      PollPdfStatus event, Emitter<CvOptimizationState> emit) async {
    try {
      final status = await repository.getPdfStatus(event.optimizationId);
      if (status == 'completed') {
        final optimization = await repository.getOptimization(event.optimizationId);
        emit(CvOptimizationPdfReady(optimization));
      }
    } catch (e) {
      emit(CvOptimizationError(_readable(e)));
    }
  }

  Future<void> _onDeleteOptimization(
      DeleteOptimization event, Emitter<CvOptimizationState> emit) async {
    try {
      await repository.deleteOptimization(event.optimizationId);
      emit(CvOptimizationDeleted());
    } catch (e) {
      emit(CvOptimizationError(_readable(e)));
    }
  }

  Future<void> _onLoadSubscriptionPlans(
      LoadSubscriptionPlans event, Emitter<CvOptimizationState> emit) async {
    emit(SubscriptionPlansLoading());
    try {
      final plans = await repository.getSubscriptionPlans(feature: event.feature);
      emit(SubscriptionPlansLoaded(plans));
    } catch (e) {
      emit(PaymentError(_readable(e)));
    }
  }

  Future<void> _onInitiatePayment(
      InitiatePayment event, Emitter<CvOptimizationState> emit) async {
    emit(PaymentInitiating());
    try {
      final result = await repository.initiatePayment(
        planId: event.planId,
        fromUrl: 'https://www.ajiriwa.net/subscription/select',
      );
      final url = result['redirect_url'] as String? ??
          result['payment_url'] as String? ??
          result['url'] as String? ??
          '';
      final trackingId = result['order_tracking_id'] as String? ??
          result['tracking_id'] as String? ??
          '';
      emit(PaymentInitiated(paymentUrl: url, trackingId: trackingId));
    } catch (e) {
      emit(PaymentError(_readable(e)));
    }
  }

  Future<void> _onCheckPaymentStatus(
      CheckPaymentStatus event, Emitter<CvOptimizationState> emit) async {
    try {
      final result = await repository.checkPaymentStatus(event.trackingId);
      final statusDesc = result['payment_status_description'] as String? ?? 'PENDING';
      emit(PaymentStatusChecked(
        status: statusDesc,
        isCompleted: statusDesc == 'Completed',
      ));
    } catch (e) {
      emit(PaymentError(_readable(e)));
    }
  }

  /// A message a person can read, instead of `Instance of 'AuthException'`.
  String _readable(Object e) {
    if (e is ServerException) return e.message;
    if (e is NetworkException) return e.message;
    if (e is AuthException) return 'Please sign in again to continue.';
    return 'Something went wrong. Please try again.';
  }
}
