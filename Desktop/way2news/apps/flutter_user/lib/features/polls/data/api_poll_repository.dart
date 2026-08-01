import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/error/failures.dart';
import '../../../core/error/typedefs.dart';
import '../../../core/network/api_exception_mapper.dart';
import '../domain/models/poll.dart';
import '../domain/repositories/poll_repository.dart';

class ApiPollRepository implements PollRepository {
  ApiPollRepository(this._dio);
  final Dio _dio;

  @override
  ResultFuture<Poll> getPoll(String pollId) async {
    return _guard(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.pollById(pollId),
      );
      return Poll.fromJson(response.data ?? <String, dynamic>{});
    });
  }

  @override
  ResultFuture<Poll> castVote(String pollId, String optionId) async {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.pollVotes(pollId),
        data: {'optionId': optionId},
      );
      return Poll.fromJson(response.data ?? <String, dynamic>{});
    });
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on DioException catch (e) {
      return Left(mapDioExceptionToFailure(e));
    } catch (e) {
      return Left(Failure.unknown(message: e.toString()));
    }
  }
}
