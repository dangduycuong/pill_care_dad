class HomeState {
  final bool isUploading;
  final String? successMessage;
  final String? errorMessage;

  const HomeState({
    this.isUploading = false,
    this.successMessage,
    this.errorMessage,
  });

  HomeState copyWith({
    bool? isUploading,
    String? successMessage,
    String? errorMessage,
  }) {
    return HomeState(
      isUploading: isUploading ?? this.isUploading,
      successMessage: successMessage,
      errorMessage: errorMessage,
    );
  }
}
