import telebot
from telebot.types import ReplyKeyboardMarkup, KeyboardButton
import json
import os

TOKEN = "8983758340:AAG9gHqz7z1aFtjrAufG3XDxvCOdAzFIG_U"
bot = telebot.TeleBot(TOKEN)

DATA_FILE = "progress.json"

def load_data():
    if os.path.exists(DATA_FILE):
        with open(DATA_FILE, "r") as f:
            return json.load(f)
    return {}

def save_data(data):
    with open(DATA_FILE, "w") as f:
        json.dump(data, f)

def main_keyboard():
    markup = ReplyKeyboardMarkup(resize_keyboard=True)
    markup.add(KeyboardButton("📋 День 1 (Ноги/Плечи)"))
    markup.add(KeyboardButton("🏋️ День 2 (Грудь/Спина)"))
    markup.add(KeyboardButton("💪 День 3 (Руки/Спина)"))
    markup.add(KeyboardButton("✅ Отчитаться"))
    markup.add(KeyboardButton("❌ Не смог"), KeyboardButton("🆘 Боль в плече"))
    return markup

@bot.message_handler(commands=['start'])
def start(message):
    bot.send_message(message.chat.id, 
                     "🏆 Привет! Я твой персональный тренер по массе.\n"
                     "Жим лежа: 60 кг 4×6. Не забудь разминку!\n\n"
                     "После тренировки → 'Отчитаться'",
                     reply_markup=main_keyboard())

@bot.message_handler(func=lambda m: m.text == "✅ Отчитаться")
def ask_bench(message):
    msg = bot.send_message(message.chat.id, "Сколько кг в ЖИМЕ ЛЕЖА сделал сегодня?")
    bot.register_next_step_handler(msg, save_bench)

def save_bench(message):
    try:
        w = float(message.text.strip())
        uid = str(message.chat.id)
        data = load_data()
        if uid not in data:
            data[uid] = {"bench": []}
        data[uid]["bench"].append(w)
        save_data(data)
        bot.send_message(message.chat.id, f"Записал: {w} кг. Молодец!\nСледующая цель: {round(w+2.5,1)} кг.", reply_markup=main_keyboard())
    except:
        bot.send_message(message.chat.id, "Ошибка. Напиши число, например 62.5", reply_markup=main_keyboard())

@bot.message_handler(func=lambda m: m.text == "🆘 Боль в плече")
def shoulder_pain(message):
    bot.send_message(message.chat.id, "⚠️ Уменьши вес на 10% и делай ротаторные упражнения.")

@bot.message_handler(func=lambda m: m.text in ["📋 День 1", "🏋️ День 2", "💪 День 3"])
def show_plan(message):
    plans = {
        "📋 День 1": "Присед 60 кг 4×8\nЖим гантелей сидя 15 кг 4×8",
        "🏋️ День 2": "Жим лежа 60 кг 4×6\nТяга блока 40 кг 4×8",
        "💪 День 3": "Румынская тяга 70 кг 4×6\nПодъем штанги на бицепс 27 кг 3×8"
    }
    bot.send_message(message.chat.id, plans[message.text])

@bot.message_handler(func=lambda m: True)
def fallback(message):
    bot.send_message(message.chat.id, "Жми на кнопки. После тренировки → 'Отчитаться'")

if __name__ == "__main__":
    print("Бот запущен и слушает сообщения...")
    bot.infinity_polling()
