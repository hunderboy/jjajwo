/// 포지션이 속한 라인 (선호 포지션과 같은 라인이면 차선으로 배치)
enum PositionLine { gk, df, mf, fw }

/// 축구 포지션 (label 은 국제 공통 약어라 다국어 처리하지 않는다)
enum Position {
  gk('GK', PositionLine.gk),
  lb('LB', PositionLine.df),
  cb('CB', PositionLine.df),
  rb('RB', PositionLine.df),
  dm('DM', PositionLine.mf),
  cm('CM', PositionLine.mf),
  am('AM', PositionLine.mf),
  lm('LM', PositionLine.mf),
  rm('RM', PositionLine.mf),
  lw('LW', PositionLine.fw),
  rw('RW', PositionLine.fw),
  st('ST', PositionLine.fw);

  final String label;
  final PositionLine line;

  const Position(this.label, this.line);
}
