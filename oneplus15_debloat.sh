#!/usr/bin/env bash
# Debloat для OnePlus 15 (CPH2747), ColorOS/OxygenOS 17.0.1 EX01 (глобальная прошивка)
#
# Сначала пробует удалить для пользователя 0 (pm uninstall --user 0).
# На Android 17 системные пакеты так удалить нельзя, и тогда скрипт
# их отключает (pm disable-user --user 0). Оба способа обратимы.
#
# Как пользоваться:
#   ./oneplus15_debloat.sh            — удалить всё, что НЕ закомментировано
#   ./oneplus15_debloat.sh restore    — вернуть всё, что НЕ закомментировано
#   ./oneplus15_debloat.sh restore com.oplus.aod   — вернуть один пакет
#
# По умолчанию включён только блок 1 («безопасно»).
# Из блоков 2 и 3 раскомментируй то, что тебе не нужно.

PACKAGES=(
  # ===== 1. БЕЗОПАСНО: реклама, телеметрия, предустановки =====
  com.amazon.appmanager                     # Amazon: сервис предустановок
  android.autoinstalls.config.oneplus       # конфиг автоустановки «рекомендуемых» приложений
  com.oplus.cota                            # докачка предустановок от оператора/региона
  com.heytap.pictorial                      # «Журнал» на экране блокировки (контент + реклама)
  com.nearme.instant.platform               # Quick Apps (мгновенные приложения)
  com.heytap.mcs                            # маркетинговые push-уведомления HeyTap
  com.oplus.statistics.rom                  # DCS: статистика использования
  com.oplus.gleanerservice                  # Gleaner: сбор данных
  com.oplus.postmanservice                  # удалённая диагностика
  com.coloros.activation                    # статистика активации телефона
  com.google.android.feedback               # отправка отзывов в Google
  com.google.android.gms.location.history   # История местоположений
  com.google.android.apps.bard              # Gemini (у тебя уже отключён)
  com.google.android.gms.supervision        # Family Link (уже отключён)
  com.google.android.devicelockcontroller   # блокировка телефонов в кредит (уже отключён)
  com.google.android.apps.work.clouddpc     # Android Device Policy (рабочий профиль)
  com.tencent.soter.soterserver             # отпечаток для оплаты в WeChat
  com.coloros.operationManual               # инструкция пользователя
  com.oplus.upgradeguide                    # «Что нового» после обновления
  com.android.egg                           # пасхалка Android
  com.android.dreams.basic                  # заставка-«сон»
  com.android.traceur                       # системная трассировка
  com.android.bookmarkprovider              # закладки (для удалённых браузеров)
  com.microsoft.deviceintegrationservice    # «Связь с Windows» (у тебя Mac)
  com.microsoftsdk.crossdeviceservicebroker # «Связь с Windows»

  # ===== 2. ПО СИТУАЦИИ: удаляй то, чем не пользуешься =====
  # --- Google ---
  # com.google.android.projection.gearhead  # Android Auto
  # com.google.android.youtube              # YouTube
  # com.google.android.gm                   # Gmail
  # com.google.android.calendar             # Google Календарь
  # com.android.chrome                      # Chrome (WebView останется)
  # com.google.android.apps.wellbeing       # Цифровое благополучие (режим сна, таймеры)
  # com.google.android.apps.safetyhub       # Личная безопасность
  # com.google.android.safetycore           # SafetyCore (сканирует изображения в Сообщениях)
  # com.google.android.apps.restore         # восстановление из облака (нужно только при настройке)
  # com.google.android.apps.adm             # Find Hub (поиск телефона)
  # com.google.android.aicore               # Gemini Nano (локальный ИИ)
  # com.google.ar.core                      # ARCore
  # com.google.android.marvin.talkback      # TalkBack
  # com.google.android.accessibility.switchaccess  # Switch Access
  # com.google.android.printservice.recommendation # рекомендации служб печати
  # --- OnePlus / ColorOS: приложения ---
  # com.coloros.assistantscreen             # «Полка» (свайп вниз справа или экран слева)
  # com.oppo.quicksearchbox                 # глобальный поиск
  # com.coloros.smartsidebar                # умная боковая панель
  # com.coloros.floatassistant              # плавающая кнопка-помощник
  # com.coloros.systemclone                 # Clone Phone (перенос данных)
  # com.coloros.compass2                    # Компас
  # com.coloros.video                       # Видеоплеер
  # com.coloros.translate                   # Переводчик
  # com.oplus.consumerIRApp                 # ИК-пульт
  # com.oneplus.brickmode                   # Zen Mode
  # com.oplus.riderMode                     # Режим курьера/мото
  # net.oneplus.widget                      # виджеты OnePlus
  # com.oplus.melody                        # приложение для наушников OnePlus Buds
  # com.oplus.cast                          # трансляция экрана (HeyCast)
  # com.oplus.securepay                     # «Защита платежей»
  # com.mediatek.omacp                      # конфиг-SMS от оператора
  # --- AI-функции ColorOS ---
  # com.oplus.aiassistant                   # AI-ассистент
  # com.oplus.aiwriter                      # AI Writer
  # com.oplus.aimemory                      # AI Mind Space / память
  # com.oplus.aicall                        # AI-помощник звонков

  # ===== 3. ДЛЯ ОПЫТНЫХ: удаляй, только если понимаешь последствия =====
  # com.oplus.engineermode                  # инженерное меню (*#*#-коды, тесты)
  # com.oplus.engineercamera                # инженерный тест камеры
  # com.oplus.engineernetwork               # инженерные настройки сети
  # com.oplus.nfcengineertest               # тест NFC
  # com.oplus.bttestmode                    # тест Bluetooth
  # com.oplus.logkit                        # сбор логов для отзыва
  # com.oplus.olc                           # сборщик логов
  # com.heytap.htms                         # HeyTap Services (облако/аккаунт OnePlus)
  # com.oneplus.account                     # аккаунт OnePlus (ломает облако и темы)
  # com.oplus.sau                           # автообновление системных приложений
  # com.oplus.sauhelper                     # автообновление системных приложений
  # com.google.android.googlequicksearchbox # приложение Google (уйдут Ассистент и Circle to Search)
  # com.google.android.tts                  # синтез речи Google
)

MODE="${1:-remove}"

adb get-state >/dev/null 2>&1 || { echo "Телефон не найден: проверь adb devices"; exit 1; }

restore_one() {
  # вернуть удалённый и включить отключённый
  local r1 r2
  r1=$(adb shell cmd package install-existing "$1" 2>&1 | tr -d '\r')
  r2=$(adb shell pm enable --user 0 "$1" 2>&1 | tr -d '\r')
  printf '%-50s %s | %s\n' "$1" "$r1" "$r2"
}

if [[ "$MODE" == "restore" ]]; then
  if [[ -n "$2" ]]; then restore_one "$2"; exit 0; fi
  for p in "${PACKAGES[@]}"; do restore_one "$p"; done
  exit 0
fi

LOG="debloat_$(date +%Y%m%d_%H%M%S).log"
for p in "${PACKAGES[@]}"; do
  res=$(adb shell pm uninstall --user 0 "$p" 2>&1 | tr -d '\r')
  if [[ "$res" == "Success" ]]; then
    status="УДАЛЁН"
  elif [[ "$res" == *"only root"* ]]; then
    # Android 17: удалять системные нельзя, отключаем
    res=$(adb shell pm disable-user --user 0 "$p" 2>&1 | tr -d '\r')
    if [[ "$res" == *"disabled-user"* ]]; then
      adb shell am force-stop "$p" >/dev/null 2>&1
      status="ОТКЛЮЧЁН"
    else
      status="НЕ ВЫШЛО: $res"
    fi
  elif [[ "$res" == *"not installed"* || "$res" == *"Unknown package"* ]]; then
    status="уже нет"
  else
    status="НЕ ВЫШЛО: $res"
  fi
  printf '%-50s %s\n' "$p" "$status" | tee -a "$LOG"
done
echo "Готово. Лог: $LOG"
