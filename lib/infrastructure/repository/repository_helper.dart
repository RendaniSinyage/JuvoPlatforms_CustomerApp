import 'package:dio/dio.dart';
import 'package:foodyman/domain/handlers/api_result.dart';
import 'package:foodyman/domain/di/dependency_manager.dart';
import 'package:foodyman/domain/handlers/network_exceptions.dart';
import 'package:foodyman/infrastructure/services/app_helpers.dart';

class RepositoryHelper {
  static Future<ApiResult<T>> fetchWithCache<T>({
    required String cacheKey,
    required Future<Response> Function() fetch,
    required T Function(dynamic) fromJson,
  }) async {
    if (await connectivityService.isConnected) {
      try {
        final response = await fetch();
        await localCacheService.put(cacheKey, response.data);
        return ApiResult.success(data: fromJson(response.data));
      } catch (e) {
        if (localCacheService.containsKey(cacheKey)) {
          final cachedData = localCacheService.get(cacheKey);
          return ApiResult.success(data: fromJson(cachedData));
        }
        return ApiResult.failure(
          error: AppHelpers.errorHandler(e),
          statusCode: NetworkExceptions.getDioStatus(e),
        );
      }
    } else {
      if (localCacheService.containsKey(cacheKey)) {
        final cachedData = localCacheService.get(cacheKey);
        return ApiResult.success(data: fromJson(cachedData));
      }
      return ApiResult.failure(
        error: AppHelpers.errorHandler("No Internet Connection"),
        statusCode: 503,
      );
    }
  }

  static String generateCacheKey(String path, Map<String, dynamic> queryParams) {
    // Convert all values to String to avoid argument error in Uri
    final Map<String, String> stringParams = {};
    queryParams.forEach((key, value) {
      if (value != null) {
        if (value is List) {
           // Handle list if necessary, but typically for query params it's key=val1&key=val2 or key[]=val1
           // Uri.queryParameters expects String or Iterable<String>
           // If it's already properly formatted in the input map (e.g. 'ids[0]': 1), then just toString()
           stringParams[key] = value.toString();
        } else {
           stringParams[key] = value.toString();
        }
      }
    });

    return '$path?${Uri(queryParameters: stringParams).query}';
  }
}
