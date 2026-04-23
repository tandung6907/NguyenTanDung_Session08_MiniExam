create database homework_ss8;
set sql_safe_updates = 0;

use homework_ss8;

-- TAO BANG
create table categories(
	category_id				int 			primary key,
    category_name			varchar(100)	not null,
    category_description	varchar(255)
);

create table books(
	book_id				int 			auto_increment primary key,
    title				varchar(150)	not null,
    `status`			int 			default 1,
    publish_date		date,
    price 				decimal(19,4),
    category_id			int,
    
    constraint fk_tx_category
    foreign key (category_id) references categories(category_id),
    
    constraint chk_tx_price
    check (price > 0)
);

create table orders(
	order_id			int				auto_increment primary key,
    customer_name		varchar(100)	not null,
    book_id				int,
    order_date			date			default (current_date),
    delivery_date		date,
    
    constraint fk_tx_book
    foreign key (book_id) references books(book_id)
);

-- THEM SUA COT
-- Thêm cột: Thêm cột author_name (VARCHAR(100), NOT NULL) vào bảng Book.
alter table books
add author_name			varchar(100)	not null
after title;

-- Sửa kiểu dữ liệu: Thay đổi cột customer_name trong bảng BookOrder thành VARCHAR(200)
alter table orders
modify customer_name 	varchar(200) 	not null;	

-- Thêm ràng buộc: Thêm ràng buộc CHECK cho bảng BookOrder để đảm bảo
-- delivery_date luôn lớn hơn hoặc bằng order_date.
alter table orders
add constraint chk_tx_delivery_date
check (delivery_date >= order_date);

-- THEM DU LIEU
insert into categories (category_id, category_name, category_description)
values
	(1, 'IT & Tech', 'Sách lập trình'),
	(2, 'Business', 'Sách kinh doanh'),
	(3, 'Novel', 'Tiểu thuyết');
    
insert into books (book_id, title, `status`, publish_date, price, category_id, author_name)
values
	(1, 'Clean Code', 1, '2020-05-10', 500000, 1, 'Robert C. Martin'),
	(2, 'Đắc Nhân Tâm', 0, '2018-08-20', 150000, 2, 'Dale Carnegie'),
	(3, 'JavaScript Nâng Cao', 1, '2023-01-15', 350000, 1, 'Kile Simpson'),
	(4, 'Nhà Giả Kim', 0, '2015-11-25', 120000, 3, 'Paulo Coelho');

insert into orders (order_id, customer_name, book_id, order_date, delivery_date)
values
	(101, 'Nguyen Hai Nam', 1, '2025-01-10', '2025-01-15'),
	(102, 'Tran Bao Ngoc', 3, '2025-02-05', '2025-02-10'),
	(103, 'Le Hoang Yen', 4, '2025-03-12', null);
    
-- SUA XOA DU LIEU
-- Tăng price thêm 50000 cho tất cả sách thuộc thể loại 'IT & Tech' (category_id = 1).
update books
set price = price + 50000
where category_id = 1;

-- Cập nhật delivery_date thành '2025-12-31' cho các đơn hàng đang có ngày giao bằng NULL.
update orders
set delivery_date = '2025-12-31'
where delivery_date is null;

-- Xóa các đơn hàng có ngày đặt (order_date) trước ngày '2025-02-01'
delete from orders
where order_date < '2025-02-01';

-- TRUY VAN
-- CASE & AS: Hiển thị title, author_name và cột status_name (Nếu status = 1 là 'Còn hàng', 0 là 'Hết hàng').
select
	title					as 'Tên Sách',
    author_name				as 'Tác Giả',
    case 
		when `status` = 1 then 'Còn Hàng'
        else 'Hết Hàng'
	end as 'Trạng Thái Sách'
from books;

-- Hàm hệ thống: Lấy danh sách sách: title viết hoa toàn bộ và một cột tính số năm xuất bản (từ publish_date đến hiện tại).
select
	title							as 'Tên Sách',
    (current_date) - publish_date	as 'Số Năm Xuất Bản'
from books;

-- INNER JOIN: Hiển thị title, price và category_name của từng cuốn sách
select
	title 							as 'Tên Sách',
    price							as 'Giá',
    category_name					as 'Tên Danh Mục Sách'
from books b
join categories c on b.category_id = c.category_id;

-- ORDER BY & LIMIT: Lấy thông tin 2 cuốn sách có giá (price) cao nhất, sắp xếp giảm dần.
select
	title							as 'Tên Sách',
    price							as 'Giá'
from books
order by price desc
limit 2;

-- GROUP BY & HAVING: Thống kê số lượng sách theo từng thể loại, chỉ hiển thị thể loại có từ 2 cuốn sách trở lên
select
	c.category_name 							as 'Thể Loại Sách',
	count(c.category_id)						as 'Số lượng'
from books b
join categories c on b.category_id = c.category_id
group by c.category_name
having count(c.category_id) >= 2;

-- Scalar Subquery: Tìm những cuốn sách có giá cao hơn mức giá trung bình của toàn bộ cửa hàng
select
	title 						as 'Tên Sách',
    author_name					as 'Tác Giả',
    price						as 'Giá',
    (select 
		avg(price) 
	from books)					as 'Giá Trung Bình'	
from books
where price > (select avg(price) from books);

-- IN Operator Subquery: Liệt kê thông tin các cuốn sách đã từng được đặt hàng ít nhất một lần.
select
	b.title 						as 'Tên Sách',
    b.author_name					as 'Tác Giả',
    b.price							as 'Giá',
    o.order_id						as 'Mã Mua Hàng'
from books b
join orders o on o.book_id = b.book_id
where o.order_id in (select order_id from orders);

-- Correlated Subquery: Tìm những cuốn sách có mức giá cao nhất trong chính thể loại của chúng
SELECT
    b.title                 AS 'Tên Sách',
    b.author_name           AS 'Tác Giả',
    b.price                 AS 'Giá Cao Nhất Trong Thể Loại',
    c.category_name         AS 'Thể Loại'
FROM books b
JOIN categories c ON b.category_id = c.category_id
WHERE b.price = (
    SELECT MAX(b2.price)        -- tìm giá cao nhất...
    FROM books b2
    WHERE b2.category_id = b.category_id  -- ...trong CÙNG thể loại với dòng b ngoài
);
