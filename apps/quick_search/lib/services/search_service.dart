import 'dart:async';
import 'package:dio/dio.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:logging/logging.dart';
import '../state/search_state.dart';

final _logger = Logger('SearchService');
final _unescape = HtmlUnescape();

// ==================== 过滤器 ====================

/// Footer/版权/导航信息关键词
const _footerKeywords = [
  'copyright',
  '版权',
  '备案',
  'icp',
  '京icp',
  '粤icp',
  '沪icp',
  'all rights reserved',
  '隐私政策',
  '用户协议',
  'terms of service',
  '使用条款',
  'cookie policy',
  '京公网安备',
  '公安备案',
  '营业执照',
  '许可证',
  'powered by',
  '技术支持',
  '联系我们',
  'about us',
  'sitemap',
  '网站地图',
  '友情链接',
  '广告合作',
  'rss订阅',
  'feed:',
  'javascript',
  '请启用',
  'please enable',
  '您的浏览器',
  '点击这里',
  'click here',
  'read more',
  'learn more',
  '查看更多',
  '了解更多',
];

/// 中文停用词（用于关键词提取）
const _stopWords = {
  '的',
  '了',
  '在',
  '是',
  '我',
  '有',
  '和',
  '就',
  '不',
  '人',
  '都',
  '一',
  '上',
  '也',
  '很',
  '到',
  '说',
  '要',
  '去',
  '你',
  '会',
  '着',
  '没有',
  '看',
  '好',
  '自己',
  '这',
  '他',
  '她',
  '它',
  '们',
  '那',
  '什么',
  '怎么',
  '如何',
  '为什么',
  '哪',
  '哪个',
  '哪些',
  '这个',
  '那个',
  '这些',
  '那些',
  '之',
  '与',
  '及',
  '或',
  '而',
  '但',
  '如果',
  '因为',
  '所以',
  '虽然',
  '但是',
  '然而',
  '因此',
  '可以',
  '可能',
  '应该',
  '需要',
  '能够',
  '已经',
  '正在',
  '将要',
  '对',
  '把',
  '被',
  '让',
  '给',
  '从',
  '向',
  '往',
  '于',
  '以',
  '为',
  '用',
  '由',
  '其',
  '其中',
  '此',
  '该',
  '每',
  '各',
  '某',
  '所',
  '者',
  '等',
  '等等',
  '如',
  '即',
  '则',
  '乃',
};

/// 检查文本是否包含足够中文
bool _isChineseContent(String text) {
  if (text.isEmpty) return false;
  return RegExp(r'[\u4e00-\u9fff]').allMatches(text).length >= 3;
}

/// 检查是否是 footer/版权/导航类无用摘要
bool _isFooterSnippet(String text) {
  if (text.length < 15) return true;
  final lower = text.toLowerCase();
  for (final kw in _footerKeywords) {
    if (lower.contains(kw.toLowerCase())) return true;
  }
  // 大量特殊符号 = 可能是代码片段或导航
  if (RegExp(r'[{}()<>\[\];=]').allMatches(text).length > 5) return true;
  // 纯数字+符号组合
  final cleaned = text.replaceAll(RegExp(r'[\d\s\.\-\:\/]'), '');
  if (cleaned.length < 8) return true;
  return false;
}

/// 提取域名
String _extractDomain(String url) {
  try {
    return Uri.parse(url).host.replaceAll('www.', '');
  } catch (_) {
    return url;
  }
}

// ==================== 搜索服务 ====================

class SearchService {
  SearchService() {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 8),
        headers: {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
              '(KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
          'Accept':
              'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
          'Accept-Language': 'zh-CN,zh;q=0.9,en;q=0.8',
        },
      ),
    );
  }

  late final Dio _dio;

  /// 流式搜索 - Bing优先，失败降级DDG
  Stream<SearchResult> searchStream(String query) async* {
    if (query.trim().isEmpty) return;

    // Bing优先
    try {
      yield* _searchBing(query);
      return;
    } catch (e) {
      _logger.warning('Bing失败，降级DDG: $e');
    }

    // DuckDuckGo降级
    try {
      yield* _searchDuckDuckGo(query);
    } catch (e) {
      throw SearchException('搜索服务暂时不可用');
    }
  }

  // ========== Bing 搜索（流式，无延迟）==========

  Stream<SearchResult> _searchBing(String query) async* {
    final resp = await _dio.get<String>(
      'https://cn.bing.com/search',
      queryParameters: {'q': query.trim(), 'setlang': 'zh-Hans', 'cc': 'cn'},
    );

    final html = resp.data ?? '';
    final blocks = RegExp(
      r'<li[^>]*class="[^"]*b_algo[^"]*"[^>]*>(.*?)</li>',
      dotAll: true,
    ).allMatches(html);

    var count = 0;
    final seenDomains = <String>{};

    for (final m in blocks) {
      if (count >= 5) break;
      final r = _parseBingBlock(m.group(1) ?? '');
      if (r != null && _isChineseContent(r.title)) {
        final domain = _extractDomain(r.url);
        if (!seenDomains.add(domain)) continue; // 域名去重
        yield r;
        count++;
      }
    }
  }

  /// 解析Bing单个结果块
  SearchResult? _parseBingBlock(String block) {
    // 链接
    final linkM = RegExp(
      r'<a[^>]*href="(https?://[^"]+)"[^>]*>',
    ).firstMatch(block);
    if (linkM == null) return null;
    var url = linkM.group(1) ?? '';
    if (url.contains('bing.com') || url.contains('microsoft.com')) return null;

    // 标题
    String title = '';
    final h2M = RegExp(
      r'<h2[^>]*>\s*<a[^>]*>(.*?)</a>\s*</h2>',
      dotAll: true,
    ).firstMatch(block);
    if (h2M != null) title = _cleanHtml(h2M.group(1) ?? '');
    if (title.isEmpty || title.length > 100) return null;

    // 摘要 - 多策略提取
    String snippet = '';

    // 策略1：b_caption p标签
    final capM = RegExp(
      r'<p[^>]*class="[^"]*b_caption[^"]*"[^>]*>(.*?)</p>',
      dotAll: true,
    ).firstMatch(block);
    if (capM != null) {
      final s = _cleanHtml(capM.group(1) ?? '');
      if (!_isFooterSnippet(s)) snippet = s;
    }

    // 策略2：最长非footer的p标签
    if (snippet.isEmpty) {
      String longest = '';
      for (final p in RegExp(
        r'<p[^>]*>(.*?)</p>',
        dotAll: true,
      ).allMatches(block)) {
        final t = _cleanHtml(p.group(1) ?? '');
        if (t.length > longest.length && !_isFooterSnippet(t)) longest = t;
      }
      snippet = longest;
    }

    // 策略3：b_snippet div
    if (snippet.isEmpty || _isFooterSnippet(snippet)) {
      final snipM = RegExp(
        r'<div[^>]*class="[^"]*b_snippet[^"]*"[^>]*>(.*?)</div>',
        dotAll: true,
      ).firstMatch(block);
      if (snipM != null) {
        final s = _cleanHtml(snipM.group(1) ?? '');
        if (!_isFooterSnippet(s)) snippet = s;
      }
    }

    if (_isFooterSnippet(snippet)) snippet = '';

    return SearchResult(
      title: title,
      snippet: snippet,
      url: url,
      source: 'bing',
    );
  }

  // ========== DuckDuckGo 搜索（流式，无延迟）==========

  Stream<SearchResult> _searchDuckDuckGo(String query) async* {
    final resp = await _dio.get<String>(
      'https://html.duckduckgo.com/html/',
      queryParameters: {'q': query.trim(), 'kl': 'cn-zh'},
    );

    final html = resp.data ?? '';
    final results = RegExp(
      r'<div[^>]*class="[^"]*result[^"]*"[^>]*>.*?'
      r'<a[^>]*class="[^"]*result__a[^"]*"[^>]*href="([^"]*)"[^>]*>(.*?)</a>'
      r'.*?<a[^>]*class="[^"]*result__snippet[^"]*"[^>]*>(.*?)</a>',
      dotAll: true,
    ).allMatches(html);

    var count = 0;
    final seenDomains = <String>{};

    for (final m in results) {
      if (count >= 5) break;
      var url = m.group(1) ?? '';
      if (url.startsWith('//')) {
        url = 'https:$url';
      } else if (url.startsWith('/l/?')) {
        final uddg = RegExp(r'uddg=([^&]+)').firstMatch(url);
        if (uddg != null) url = Uri.decodeComponent(uddg.group(1) ?? '');
      }

      final title = _cleanHtml(m.group(2) ?? '');
      final snippet = _cleanHtml(m.group(3) ?? '');

      if (title.isNotEmpty &&
          url.isNotEmpty &&
          !url.contains('duckduckgo.com') &&
          _isChineseContent(title)) {
        final domain = _extractDomain(url);
        if (!seenDomains.add(domain)) continue;
        yield SearchResult(
          title: title,
          snippet: _isFooterSnippet(snippet) ? '' : snippet,
          url: url,
          source: 'duckduckgo',
        );
        count++;
      }
    }
  }

  // ==================== 本地提炼算法（无大脑时使用）====================

  /// 去重 + 提炼 + 总结 - 无大脑时的核心能力
  ///
  /// 步骤：
  /// 1. 标题相似度去重（同站不同页面的重复内容）
  /// 2. 从摘要中提取关键句子
  /// 3. 提取高频关键词
  /// 4. 生成结构化提炼结果
  String refineAndSummarize(List<SearchResult> results, String query) {
    if (results.isEmpty) return '未找到相关信息。';

    // Step 1: 去重（标题相似度）
    final deduped = _deduplicateByTitle(results);

    // Step 2: 从每个结果中提取关键句
    final keyPoints = <String>[];
    for (final r in deduped) {
      final point = _extractKeyPoint(r.snippet, query);
      if (point.isNotEmpty) keyPoints.add(point);
    }

    // Step 3: 提取关键词
    final keywords = _extractKeywords(deduped, query);

    // Step 4: 组装输出
    final buf = StringBuffer();
    buf.writeln('关于「$query」的要点提炼：\n');

    // 要点列表
    for (var i = 0; i < keyPoints.length && i < 5; i++) {
      buf.writeln('${i + 1}. ${keyPoints[i]}');
    }

    // 关键词
    if (keywords.isNotEmpty) {
      buf.writeln('\n关键词：${keywords.take(6).join(' · ')}');
    }

    // 来源统计
    final sources = deduped.map((r) => _extractDomain(r.url)).toSet();
    buf.writeln('\n来源：${sources.join('、')}（共 ${deduped.length} 条结果）');

    return buf.toString().trim();
  }

  /// 标题相似度去重 - 轻量版（基于标题重叠度）
  List<SearchResult> _deduplicateByTitle(List<SearchResult> results) {
    final kept = <SearchResult>[];

    for (final candidate in results) {
      bool isDuplicate = false;
      for (final existing in kept) {
        if (_titleSimilarity(candidate.title, existing.title) > 0.65) {
          isDuplicate = true;
          break;
        }
      }
      if (!isDuplicate) kept.add(candidate);
    }

    return kept;
  }

  /// 计算两个标题的相似度（基于公共子串比例）
  double _titleSimilarity(String a, String b) {
    if (a.isEmpty || b.isEmpty) return 0;
    final setA = _toCharSet(a);
    final setB = _toCharSet(b);
    if (setA.isEmpty || setB.isEmpty) return 0;
    final intersection = setA.intersection(setB);
    final union = setA.union(setB);
    return intersection.length / union.length;
  }

  Set<String> _toCharSet(String s) {
    // 取所有非停用的汉字/字符作为特征
    return s.split('').where((c) => !_stopWords.contains(c)).toSet();
  }

  /// 从摘要中提取关键句（最包含查询相关信息的句子）
  String _extractKeyPoint(String snippet, String query) {
    if (snippet.isEmpty) return '';

    // 按句号、问号、感叹号分割
    final sentences = snippet
        .replaceAll(RegExp(r'[。！？!?\n]'), '|')
        .split('|')
        .map((s) => s.trim())
        .where((s) => s.length > 8)
        .toList();

    if (sentences.isEmpty) {
      // 无法分割，截取前80字
      return snippet.length > 80 ? '${snippet.substring(0, 80)}...' : snippet;
    }

    // 选最长的句子（通常信息密度最高）
    sentences.sort((a, b) => b.length.compareTo(a.length));
    var best = sentences.first;

    // 截断过长的
    if (best.length > 100) best = '${best.substring(0, 100)}...';
    return best;
  }

  /// 提取关键词 - 基于词频（排除停用词和查询词）
  List<String> _extractKeywords(List<SearchResult> results, String query) {
    // 收集所有文本
    final allText = results.map((r) => '${r.title} ${r.snippet}').join(' ');

    // 分词（简单按字符分割，取连续中文/英文块）
    final words = <String>[];
    final buffer = StringBuffer();

    for (var i = 0; i < allText.length; i++) {
      final c = allText[i];
      final isCjk = RegExp(r'[\u4e00-\u9fff]').hasMatch(c);
      final isLetter = RegExp(r'[a-zA-Z]').hasMatch(c);

      if (isCjk || isLetter) {
        buffer.write(c);
      } else {
        if (buffer.isNotEmpty) {
          words.add(buffer.toString());
          buffer.clear();
        }
      }
    }
    if (buffer.isNotEmpty) words.add(buffer.toString());

    // 过滤：长度>=2、非停用词、非查询词的一部分
    final queryChars = query.replaceAll(' ', '').split('');
    final filtered = words.where((w) {
      if (w.length < 2) return false;
      if (_stopWords.contains(w)) return false;
      // 排除查询词本身
      if (queryChars.any((qc) => w.contains(qc) && w.length <= qc.length + 1)) {
        return false;
      }
      return true;
    }).toList();

    // 统计频率
    final freq = <String, int>{};
    for (final w in filtered) {
      freq[w] = (freq[w] ?? 0) + 1;
    }

    // 按频次排序，取top
    final sorted = freq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(10).map((e) => e.key).toList();
  }

  /// 基础本地摘要（降级方案）- 简单罗列
  String generateLocalSummary(List<SearchResult> results, String query) {
    if (results.isEmpty) return '未找到相关信息。';

    final buf = StringBuffer();
    buf.writeln('关于「$query」的搜索结果：\n');

    final count = results.length > 5 ? 5 : results.length;
    for (var i = 0; i < count; i++) {
      final r = results[i];
      buf.writeln('${i + 1}. 【${r.title}】');
      if (r.snippet.isNotEmpty) {
        var s = r.snippet;
        if (s.length > 120) s = '${s.substring(0, 120)}...';
        buf.writeln('   $s');
      }
      buf.writeln('   来源：${_extractDomain(r.url)}');
    }

    buf.writeln('\n共找到 ${results.length} 条结果。');
    return buf.toString().trim();
  }

  /// 清理HTML
  String _cleanHtml(String html) {
    var t = html.replaceAll(RegExp(r'<[^>]+>'), '');
    t = _unescape.convert(t);
    return t.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

class SearchException implements Exception {
  SearchException(this.message);
  final String message;
  @override
  String toString() => message;
}
