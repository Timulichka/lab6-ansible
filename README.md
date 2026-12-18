# lab6-ansible

Лабораторна робота № 6 з дисципліни «Основи DevOps»: управління конфігураціями за допомогою Ansible.
Інвентар, плейбуки для налаштування nginx, змінні та шаблони Jinja2, обробники, умовні оператори,
цикли, перевірка синтаксису, пробний запуск та ідемпотентність.

## Тестове середовище

Ansible не працює на Windows як керуючий вузол, тому все середовище запускається в Docker
(`env/docker-compose.yml`), без віртуальних машин і хмари:

| Вузол | Образ | Адреса | Роль |
|---|---|---|---|
| control | Ubuntu 24.04 + Ansible (ansible-core 2.16) | 172.30.6.5 | керуючий вузол, а також `localhost` для `inventory-local.ini` |
| web1, web2 | Ubuntu 24.04 + systemd + sshd | 172.30.6.10, .11 | група `webservers` |
| db1 | AlmaLinux 9 + systemd + sshd | 172.30.6.20 | група `dbservers`, `ansible_os_family == "RedHat"` |

Підключення до web1, web2, db1 - SSH від імені `ubuntu` з ключем (sudo без пароля). Пару ключів
генерує керуючий вузол під час першого запуску в каталог `../../lab6-work/keys` (змінна `LAB6_KEYS`),
поза цим репозиторієм; у Git ключів немає (`.gitignore`).

Для індивідуального завдання (етап 5 проєкту TaxiLive) керуючий вузол додатково бачить репозиторій
`taxilive` (`/taxilive`, лише читання) і kubeconfig локального кластера minikube (`/kube/config`,
теж поза Git), щоб виконувати плейбук `deploy/ansible/platform.yml` з модулями `kubernetes.core`.

```bash
cd env
docker compose up -d --build
docker exec -it lab6-control bash      # далі всі команди на керуючому вузлі
ansible all -i part1/inventory.ini -i part2/inventory.ini -m ping
```

## Структура

```
env/                         Docker Compose і Dockerfile вузлів
part1/inventory.ini          завдання 1.1: група webservers (web1, web2), спільні змінні [all:vars]
part1/webserver.yml          завдання 1.2: apt cache, nginx, служба nginx
part2/inventory.ini          завдання 2.1: webservers (web1) і dbservers (db1)
part2/inventory-local.ini    локальний вузол (ansible_connection=local), доданий до webservers
part2/basic.yml              завдання 2.2: пакети, служба, каталог /var/www/myapp
part2/group_vars/webservers.yml  завдання 2.3: http_port, server_name, document_root
part2/templates/nginx.conf.j2    шаблон віртуального хоста nginx
part2/playbook.yml           завдання 2.3: шаблон + посилання sites-enabled + обробник Restart nginx
part2/advanced.yml           завдання 2.4: when за ansible_os_family, loop для користувачів і файлів
part2/file1.txt, file2.txt   файли, які копіює модуль copy
part2/site.yml               уся частина 2 одним запуском (basic + playbook + advanced)
```

Плейбук завдання 2.2 збережено як `basic.yml`, бо в завданні 2.3 файл `playbook.yml` замінюється
версією з шаблоном, а для нового сервера потрібні обидва кроки.

## Запуск

```bash
# частина 1
cd /work/part1
ansible-playbook -i inventory.ini webserver.yml --syntax-check
ansible-playbook -i inventory.ini webserver.yml --check
ansible-playbook -i inventory.ini webserver.yml

# частина 2
cd /work/part2
ansible-playbook basic.yml --syntax-check
ansible-playbook -i inventory.ini basic.yml --check
ansible-playbook -i inventory.ini basic.yml
ansible-playbook -i inventory-local.ini basic.yml --connection=local
ansible-playbook -i inventory.ini playbook.yml        # шаблон nginx, обробник
ansible-playbook -i inventory.ini advanced.yml        # when, loop, skipping
ansible-playbook -i inventory.ini site.yml            # повторно: changed=0

# лише один хост або група
ansible-playbook -i inventory.ini advanced.yml --limit db1
```

Перевірка результату:

```bash
ansible web1 -i inventory.ini -m command -a 'cat /etc/nginx/sites-available/example.com'
ansible web1 -i inventory.ini -b -m command -a 'nginx -t'
ansible all -i inventory.ini -m command -a 'id deploy'
curl -sI -H 'Host: example.com' http://172.30.6.10/index.nginx-debian.html
```

Зміна порту (як на захисті): `http_port: 8080` у `group_vars/webservers.yml`, далі
`ansible-playbook -i inventory.ini playbook.yml --check --diff` і застосування - змінюється лише
конфігурація сайту, після чого один раз виконується обробник `Restart nginx`.

## Зупинка

```bash
cd env
docker compose down        # контейнери; образи і ключі залишаються
```
