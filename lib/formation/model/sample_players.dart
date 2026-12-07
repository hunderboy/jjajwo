import 'package:jjajwo/formation/model/player.dart';
import 'package:jjajwo/formation/model/position.dart';

/// 임시 선수 데이터 (우리팀 13명 + 용병 3명)
/// TODO: 선수 API / 관리자 입력이 생기면 교체한다.
const samplePlayers = [
  // 우리팀
  Player(id: 1, name: '김민준', preferredPositions: [Position.gk]),
  Player(
    id: 2,
    name: '이서준',
    preferredPositions: [Position.cb, Position.rb, Position.dm],
  ),
  Player(id: 3, name: '박도윤', preferredPositions: [Position.cb, Position.lb]),
  Player(
    id: 4,
    name: '최예준',
    preferredPositions: [Position.lb, Position.lm, Position.cb],
  ),
  Player(
    id: 5,
    name: '정시우',
    preferredPositions: [Position.rb, Position.rm, Position.cb],
  ),
  Player(
    id: 6,
    name: '강하준',
    preferredPositions: [Position.dm, Position.cm, Position.cb],
  ),
  Player(
    id: 7,
    name: '조지호',
    preferredPositions: [Position.cm, Position.am, Position.dm],
  ),
  Player(
    id: 8,
    name: '윤주원',
    preferredPositions: [Position.cm, Position.rm, Position.am],
  ),
  Player(
    id: 9,
    name: '장지후',
    preferredPositions: [Position.am, Position.cm, Position.lw],
  ),
  Player(
    id: 10,
    name: '임준우',
    preferredPositions: [Position.st, Position.am, Position.rw],
  ),
  Player(
    id: 11,
    name: '한도현',
    preferredPositions: [Position.lw, Position.lm, Position.st],
  ),
  Player(
    id: 12,
    name: '오건우',
    preferredPositions: [Position.rw, Position.rm, Position.st],
  ),
  Player(id: 13, name: '서현우', preferredPositions: [Position.gk, Position.cb]),
  // 용병
  Player(
    id: 14,
    name: '신우진',
    isMercenary: true,
    preferredPositions: [Position.st, Position.rw],
  ),
  Player(
    id: 15,
    name: '권선우',
    isMercenary: true,
    preferredPositions: [Position.cm, Position.dm, Position.cb],
  ),
  Player(
    id: 16,
    name: '황연우',
    isMercenary: true,
    preferredPositions: [Position.lb, Position.lm],
  ),
];
