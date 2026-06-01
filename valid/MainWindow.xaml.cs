using System;
using System.Data;
using System.IO;
using System.Linq;
using System.Net;
using System.Windows;
using System.Windows.Media;
using Word = Microsoft.Office.Interop.Word;

namespace valid
{
    public partial class MainWindow : Window
    {
        private string currentInn = "";

        public MainWindow()
        {
            InitializeComponent();
        }

        private void GetData(object sender, RoutedEventArgs e)
        {
            try
            {
                var req = WebRequest.Create("http://localhost:4444/TransferSimulator/inn");
                var res = req.GetResponse();

                string json;
                using (var sr = new StreamReader(res.GetResponseStream()))
                {
                    json = sr.ReadToEnd();
                }

                res.Close();

                currentInn = json.Split('"')[3];   // Извлекаем ИНН из JSON

                InnBox.Text = currentInn;
                ResultText.Text = "";
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка получения данных:\n{ex.Message}", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void PushData(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrWhiteSpace(currentInn))
            {
                MessageBox.Show("Сначала получите данные!", "Предупреждение");
                return;
            }

            bool isValid = ValidateInn(currentInn);
            string resultText = isValid ? "Успешно" : "Не успешно";

            ResultText.Text = resultText;
            ResultText.Foreground = isValid ? Brushes.Green : Brushes.Red;

            WriteToTestCase(currentInn, isValid, resultText);
        }

        // Валидация ИНН (два критерия)
        private bool ValidateInn(string inn)
        {
            if (string.IsNullOrWhiteSpace(inn))
                return false;

            // Критерий 1: Длина = 10 символов
            if (inn.Length != 10)
                return false;

            // Критерий 2: Только цифры
            if (!inn.All(char.IsDigit))
                return false;

            return true;
        }

        private void WriteToTestCase(string inn, bool isValid, string result)
        {
            try
            {
                string docPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "ТестКейс.docx");
                string fullPath = Path.GetFullPath(docPath);

                if (!File.Exists(fullPath))
                {
                    MessageBox.Show($"Файл ТестКейс.docx не найден:\n{fullPath}");
                    return;
                }

                Word.Application wordApp = new Word.Application();
                wordApp.Visible = false;

                Word.Document doc = wordApp.Documents.Open(fullPath);
                Word.Table table = doc.Tables[1];

                Word.Row newRow = table.Rows.Add();

                newRow.Cells[1].Range.Text = $"Ввод ИНН: {inn}";
                newRow.Cells[2].Range.Text = isValid ? "Корректный ИНН" : "ИНН некорректный";
                newRow.Cells[3].Range.Text = result;

                doc.Save();
                doc.Close();
                wordApp.Quit();

                MessageBox.Show("Результат успешно записан в ТестКейс.docx", "Готово");
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка записи в Word:\n{ex.Message}", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }
    }
}