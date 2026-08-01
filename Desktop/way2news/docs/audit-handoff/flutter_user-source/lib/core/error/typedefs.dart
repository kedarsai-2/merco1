import 'failures.dart';

/// Repository operations return [Either] — Left = failure, Right = success.
typedef Result<T> = Either<Failure, T>;
typedef ResultFuture<T> = Future<Either<Failure, T>>;

sealed class Either<L, R> {
  const Either();

  bool get isRight => this is Right<L, R>;
  bool get isLeft => this is Left<L, R>;

  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) {
    return switch (this) {
      Left<L, R>(:final value) => onLeft(value),
      Right<L, R>(:final value) => onRight(value),
    };
  }
}

final class Right<L, R> extends Either<L, R> {
  const Right(this.value);
  final R value;
}

final class Left<L, R> extends Either<L, R> {
  const Left(this.value);
  final L value;
}
