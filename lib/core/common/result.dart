/// Generic Result class representing either a Success with data [S] or a Failure with error [F].
sealed class Result<S, F> {
  const Result();

  bool get isSuccess => this is Success<S, F>;
  bool get isFailure => this is Failure<S, F>;

  S? get dataOrNull => isSuccess ? (this as Success<S, F>).data : null;
  F? get errorOrNull => isFailure ? (this as Failure<S, F>).error : null;

  R fold<R>({
    required R Function(S data) onSuccess,
    required R Function(F error) onFailure,
  }) {
    if (this is Success<S, F>) {
      return onSuccess((this as Success<S, F>).data);
    } else {
      return onFailure((this as Failure<S, F>).error);
    }
  }
}

class Success<S, F> extends Result<S, F> {
  final S data;
  const Success(this.data);
}

class Failure<S, F> extends Result<S, F> {
  final F error;
  const Failure(this.error);
}
