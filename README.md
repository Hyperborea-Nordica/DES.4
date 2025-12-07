# DES File Encryption Utility

Полноценная Windows CLI утилита для шифрования файлов алгоритмом DES, основанная на реализации из книги Брюса Шнайера "Прикладная криптография".

## Возможности

- ✅ Шифрование и дешифрование файлов любого размера
- ✅ Режимы работы: ECB и CBC (с IV)
- ✅ Поддержка паролей и hex-ключей
- ✅ PKCS#7 padding для корректной обработки файлов
- ✅ Компиляция под MinGW (GCC) и MSVC
- ✅ Подробный verbose режим
- ✅ Совместимость с Windows

## Компиляция

### MinGW (GCC)

```bash
mingw32-make -f Makefile.win
```

### Microsoft Visual C++ (MSVC)

```bash
nmake -f Makefile.win USE_MSVC=1
```

### Быстрая сборка

Если у вас установлен GCC:

```bash
gcc -O3 -o desutil.exe desutil.c fastdes.c
```

## Использование

### Базовые примеры

**Шифрование файла с паролем:**

```bash
desutil.exe -e -p MyPassword input.txt encrypted.bin
```

**Дешифрование файла:**

```bash
desutil.exe -d -p MyPassword encrypted.bin decrypted.txt
```

**Шифрование с hex-ключом:**

```bash
desutil.exe -e -k 0123456789ABCDEF data.bin output.bin
```

**Использование режима ECB:**

```bash
desutil.exe -e -p MyPassword -m ecb input.txt output.bin
```

**Verbose режим:**

```bash
desutil.exe -e -p MyPassword -v input.txt output.bin
```

### Параметры командной строки

```
Опции:
  -e              Режим шифрования (по умолчанию)
  -d              Режим дешифрования
  -k <key>        Hex-ключ (16 hex цифр, 8 байт)
  -p <password>   Использовать пароль (будет преобразован в ключ)
  -m <mode>       Режим: ecb или cbc (по умолчанию: cbc)
  -v              Подробный вывод
  -h              Показать справку
```

## Режимы работы

### CBC (Cipher Block Chaining) - Рекомендуется

CBC режим более безопасен для большинства применений. Использует IV (вектор инициализации), который автоматически генерируется и сохраняется в начале зашифрованного файла.

**Преимущества:**
- Одинаковые блоки шифруются по-разному
- Защита от анализа паттернов
- Стандарт для большинства криптографических приложений

**Использование:**

```bash
desutil.exe -e -p password -m cbc input.txt output.bin
desutil.exe -d -p password -m cbc output.bin decrypted.txt
```

### ECB (Electronic Codebook)

ECB режим шифрует каждый блок независимо. Менее безопасен, но может быть полезен для некоторых специфических случаев.

**Использование:**

```bash
desutil.exe -e -p password -m ecb input.txt output.bin
```

## Тестирование

### Автоматический тест

```bash
mingw32-make -f Makefile.win test
```

Этот тест:
1. Создаёт тестовый файл
2. Шифрует его
3. Дешифрует
4. Сравнивает результат с оригиналом

### Демонстрация алгоритма DES

```bash
mingw32-make -f Makefile.win demo
```

Запускает оригинальную demo программу из книги Шнайера.

### Ручное тестирование

```bash
# Создаём тестовый файл
echo "Secret message!" > test.txt

# Шифруем
desutil.exe -e -p MySecret -v test.txt encrypted.bin

# Дешифруем
desutil.exe -d -p MySecret -v encrypted.bin result.txt

# Проверяем
type result.txt
```

## Технические детали

### Алгоритм DES

- **Размер ключа:** 56 бит (8 байт с битами чётности)
- **Размер блока:** 64 бита (8 байт)
- **Раунды:** 16 раундов Фейстеля
- **Padding:** PKCS#7

### Структура зашифрованного файла (CBC)

```
[IV (8 байт)] [Зашифрованные данные...] [Padding]
```

### Структура зашифрованного файла (ECB)

```
[Зашифрованные данные...] [Padding]
```

### Преобразование пароля в ключ

Утилита использует простую хеш-функцию для преобразования пароля в 8-байтовый ключ:
- XOR символов пароля с вращением
- Дополнительное перемешивание битов

**Внимание:** Для production использования рекомендуется использовать PBKDF2 или подобные функции деривации ключей.

## Исходные файлы

- `fastdes.c` - Оригинальная реализация DES от Stuart Levy (Minnesota Supercomputer Center)
- `desutil.c` - CLI утилита для работы с файлами
- `fdemo.c` - Оригинальная демонстрационная программа
- `ftest.c` - Программа сравнения с UNIX crypt()
- `Makefile.win` - Makefile для Windows
- `readmef.des` - Оригинальная документация

## Безопасность

**⚠️ ВАЖНОЕ ПРЕДУПРЕЖДЕНИЕ:**

1. **DES устарел** - современные компьютеры могут взломать DES за разумное время
2. Для реальной защиты используйте **AES-256** или другие современные алгоритмы
3. Эта утилита создана для **образовательных целей** и изучения криптографии
4. Не используйте для защиты критически важных данных

### Рекомендации для производственного использования:

- Используйте AES (Rijndael) с 256-битными ключами
- Применяйте PBKDF2, bcrypt или Argon2 для деривации ключей
- Используйте аутентифицированное шифрование (GCM, CCM)
- Добавьте проверку целостности (HMAC)

## Производительность

На современном ПК (по данным из книги - обновлено):

- **Intel Core i5/i7:** ~0.001-0.01 мкс на блок
- **Старые системы (из readmef.des):**
  - SUN-4: 103 мкс
  - VAX 11/750: 1720 мкс
  - PC w/Turbo C: 44000 мкс (без оптимизации)

## Примеры использования

### Шифрование конфиденциального документа

```bash
desutil.exe -e -p "Very$ecure!Pass123" -v document.docx encrypted.bin
```

### Массовая обработка

```batch
@echo off
for %%f in (*.txt) do (
    echo Encrypting %%f...
    desutil.exe -e -p MyPassword %%f %%f.enc
)
```

### Интеграция в скрипты

```batch
@echo off
set PASSWORD=SecretPass123
desutil.exe -e -p %PASSWORD% -m cbc input.dat output.enc
if %ERRORLEVEL% EQU 0 (
    echo Encryption successful!
    del input.dat
) else (
    echo Encryption failed!
)
```

## История

Этот код основан на реализации DES из книги Брюса Шнайера "Applied Cryptography" (Прикладная криптография), одной из самых известных книг по криптографии.

**Оригинальный автор fastdes.c:** Stuart Levy, Minnesota Supercomputer Center, April 1988

**Адаптация для Windows CLI:** 2025

## Лицензия

Код распространяется в образовательных целях. Оригинальная реализация из книги "Applied Cryptography".

## Дополнительные утилиты

### fdemo.exe

Оригинальная демо-программа для тестирования DES:

```bash
fdemo.exe 0123456789ABCDEF -demo
```

### ftest.exe (только UNIX)

Программа сравнения с системным crypt():

```bash
ftest 0123456789ABCDEF 0011223344556677
```

## Устранение неполадок

### Ошибка "Cannot open file"

- Проверьте права доступа к файлам
- Убедитесь, что путь указан правильно
- Используйте кавычки для путей с пробелами

### Неверный результат дешифрования

- Убедитесь, что используете тот же пароль/ключ
- Проверьте, что режим (ECB/CBC) совпадает
- Убедитесь, что файл не был изменён

### Проблемы компиляции

**MinGW не найден:**
```bash
# Установите MinGW или используйте MSYS2
pacman -S mingw-w64-x86_64-gcc
```

**MSVC не найден:**
```bash
# Используйте Developer Command Prompt for VS
# Или запустите vcvarsall.bat
```

## Контакты и поддержка

Для вопросов и предложений создавайте issues в репозитории проекта.

## Полезные ссылки

- [Applied Cryptography by Bruce Schneier](https://www.schneier.com/books/applied-cryptography/)
- [DES на Wikipedia](https://en.wikipedia.org/wiki/Data_Encryption_Standard)
- [NIST DES Specification](https://csrc.nist.gov/publications/detail/fips/46/3/archive/1999-10-25)

---

**Сделано с ❤️ на основе классической криптографии**

