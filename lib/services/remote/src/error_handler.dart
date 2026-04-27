import 'package:dartz/dartz.dart';

typedef EitherSuccess<T> = Future<Either<String, T>>;
typedef EitherSuccessResponse<T> = Either<String, T>;
