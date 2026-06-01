using System;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using test2.Classes;
using test2.Models;

namespace test2.Pages
{
    public partial class LoginPage : Page
    {
        private int currentStep = 1;
        private Button[] captchaButtons;

        public LoginPage()
        {
            InitializeComponent();
            InitializeCaptcha();
        }

        private void InitializeCaptcha()
        {
            captchaButtons = new Button[] { btn1, btn2, btn3, btn4 };
            ShuffleAndAssignCaptcha();
        }

        private void ShuffleAndAssignCaptcha()
        {
            currentStep = 1;

            var pieces = new[]
            {
                new { Number = 1, File = "1.png" },
                new { Number = 2, File = "2.png" },
                new { Number = 3, File = "3.png" },
                new { Number = 4, File = "4.png" }
            };

            var shuffledPieces = pieces.OrderBy(x => Guid.NewGuid()).ToArray();

            for (int i = 0; i < captchaButtons.Length; i++)
            {
                var piece = shuffledPieces[i];
                var btn = captchaButtons[i];

                btn.IsEnabled = true;
                btn.Tag = piece.Number;
                btn.BorderBrush = Brushes.Gray;
                btn.BorderThickness = new Thickness(2);

                string imagePath = $"pack://application:,,,/Images/{piece.File}";
                ((Image)btn.Content).Source = new BitmapImage(new Uri(imagePath, UriKind.Absolute));
            }
        }

        private void CaptchaButton_Click(object sender, RoutedEventArgs e)
        {
            Button btn = sender as Button;
            if (btn == null) return;

            int clickedNumber = (int)btn.Tag;

            if (clickedNumber == currentStep)
            {
                // Правильный фрагмент — зелёная окантовка
                btn.BorderBrush = Brushes.LimeGreen;
                btn.BorderThickness = new Thickness(4);
                btn.IsEnabled = false;

                currentStep++;

                if (currentStep > 4)
                {
                    MessageBox.Show("Капча успешно пройдена!", "Успех",
                                   MessageBoxButton.OK, MessageBoxImage.Information);
                }
            }
            else
            {
                MessageBox.Show($"Неверный порядок!\nСледующим должен быть фрагмент: {currentStep}",
                               "Ошибка", MessageBoxButton.OK, MessageBoxImage.Warning);
                ShuffleAndAssignCaptcha(); // Перемешиваем заново
            }
        }

        private void BtnSign_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(TxbLogin.Text) || string.IsNullOrWhiteSpace(TxbPassword.Text))
                {
                    MessageBox.Show("Введите логин и пароль!", "Предупреждение");
                    return;
                }

                if (currentStep <= 4)
                {
                    MessageBox.Show("Сначала правильно соберите пазл (1 -> 2 -> 3 -> 4)!", "Ошибка");
                    return;
                }

                var user = AppData.db.Users.FirstOrDefault(u => u.Login == TxbLogin.Text);

                if (user?.Is_Blocked == true)
                {
                    MessageBox.Show("Вы заблокированы. Обратитесь к администратору.", "Доступ запрещён");
                    return;
                }

                var currentUser = AppData.db.Users.FirstOrDefault(u =>
                    u.Login == TxbLogin.Text && u.Password_Hash == TxbPassword.Text);

                if (currentUser == null)
                {
                    if (user != null)
                    {
                        user.Failed_Attempts = (user.Failed_Attempts ?? 0) + 1;

                        if (user.Failed_Attempts >= 3)
                        {
                            user.Is_Blocked = true;
                            AppData.db.SaveChanges();
                            MessageBox.Show("Вы заблокированы. Обратитесь к администратору.", "Ошибка");
                        }
                        else
                        {
                            AppData.db.SaveChanges();
                            MessageBox.Show($"Неверный логин или пароль.\nПопыток осталось: {3 - user.Failed_Attempts}", "Ошибка");
                        }
                    }
                    else
                    {
                        MessageBox.Show("Неверный логин или пароль", "Ошибка");
                    }
                    ShuffleAndAssignCaptcha();
                    return;
                }

                currentUser.Failed_Attempts = 0;
                AppData.db.SaveChanges();

                MessageBox.Show("Вы успешно авторизовались!", "Успех");

                if (currentUser.ID_Role == 1)
                    NavigationService.Navigate(new AdminPage());
                else
                    NavigationService.Navigate(new UserPage());
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Произошла ошибка: {ex.Message}", "Ошибка");
            }
        }
    }
}