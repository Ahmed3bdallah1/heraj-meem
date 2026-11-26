const _videoExtensions = {'mp4', 'mov', 'm4v', 'webm', '3gp', 'mkv', 'avi'};

const _mimeByExtension = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'webp': 'image/webp',
  'gif': 'image/gif',
  'heic': 'image/heic',
  'mp4': 'video/mp4',
  'mov': 'video/quicktime',
  'm4v': 'video/x-m4v',
  'webm': 'video/webm',
  '3gp': 'video/3gpp',
  'mkv': 'video/x-matroska',
  'avi': 'video/x-msvideo',
};

String _extension(String path) {
  final clean = path.split('?').first.split('#').first;
  final dot = clean.lastIndexOf('.');
  return dot < 0 ? '' : clean.substring(dot + 1).toLowerCase();
}

bool isVideoPath(String path) => _videoExtensions.contains(_extension(path));

String? mimeTypeForPath(String path) => _mimeByExtension[_extension(path)];
