drop database if exists hackathon;
create database hackathon;
use hackathon;
	-- Tạo 4 bảng Movies, Showtimes, Customers, Tickets với cấu trúc và kiểu dữ liệu như mô tả. Đảm bảo khóa chính, khóa ngoại
create table movies(
movie_id varchar(5) primary key ,
title varchar(100) not null unique,
duration int not null,
category varchar(50) not null
);

create table showtimes(
show_id varchar(5) primary key,
movie_id varchar(5),
foreign key(movie_id)references movies (movie_id),
room_name varchar(50) not null,
start_time datetime not null,
ticket_price decimal(10,2) not null
);

create table customers(
customer_id varchar(5) primary key,
full_name varchar(100) not null,
email varchar(100) not null unique,
phone varchar(15) not null unique
);

create table tickets(
ticket_id int primary key auto_increment,
show_id varchar(5),
foreign key(show_id)references showtimes (show_id),
customer_id varchar(5),
foreign key(customer_id)references customers (customer_id),
seat_number varchar(10) not null,
status varchar(20) not null
);
	-- Thêm ràng buộc UNIQUE cho cặp seat_number ở bảng Tickets để tránh trùng ghế trong cùng 1 suất chiếu.

alter table tickets
modify column seat_number varchar(10) not null unique;

	-- Chèn dữ liệu
insert into movies(movie_id,title,duration,category)
values
('M01','Avatar 2',190,'Hành động'),
('M02','Joker',120,'Tâm lý'),
('M03','Toy Story 4',100,'Hoạt hình'),
('M04','Interstellar',169,'Khoa học');

insert into showtimes(show_id,movie_id,room_name,start_time,ticket_price)
values
('S01','M01','Cinema 01','2025-10-01 19:00:00',120000.00),
('S02','M02','Cinema 02','2025-10-01 20:00:00',90000.00),
('S03','M03','Cinema 01','2025-10-02 09:00:00',80000.00),
('S04','M04','Cinema 03','2025-10-02 14:00:00',150000.00);

insert into customers(customer_id,full_name,email,phone)
values
('C01','Nguyễn Văn An','an.nv@gmail.com','0911111111'),
('C02','Nguyễn Thị Mai','mai.nt@gmail.com','0922222222'),
('C03','Trần Quang Hải','hai.tq@gmail.com','0933333333');

insert into tickets(show_id,customer_id,seat_number,status)
values
('S01','C01','A01','Booked'),
('S02','C02','B05','Booked'),
('S01','C03','A02','Cancelled'),
('S04','C01','C10','Booked'),
('S03','C02','D01','Booked');

	-- Suất chiếu 'S01' đang rất hot, hãy tăng giá vé (ticket_price) lên 10%.
update showtimes
set ticket_price = ticket_price*1.1
where show_id = 'S01';

	-- Cập nhật số điện thoại của khách hàng 'Nguyễn Văn An' thành '0988888888'.	
update customers
set phone = '0988888888'
where full_name = 'Nguyễn Văn An';

	-- Xóa tất cả các vé trong bảng Tickets có trạng thái là 'Cancelled'.	
delete from tickets where status = 'Cancelled';

	-- Liệt kê danh sách các phim có thời lượng (duration) trên 120 phút.
select * from movies
where duration > 120;

	-- Lấy thông tin full_name, email của những khách hàng có tên chứa từ khóa 'Mai'.
select full_name,email from customers
where full_name like '%Mai%';

		-- Hiển thị danh sách các suất chiếu gồm show_id, room_name, start_time, sắp xếp theo start_time giảm dần.
select show_id,room_name,start_time from showtimes
order by start_time desc;

	-- Lấy ra 3 suất chiếu có giá vé (ticket_price) cao nhất trong rạp.
select * from showtimes
order by ticket_price desc
limit 3;

	-- Hiển thị title, duration từ bảng Movies, bỏ qua 1 phim đầu tiên và lấy 2 phim tiếp theo.
select title,duration from movies
limit 2 offset 1;

	-- Hiển thị danh sách gồm: ticket_id, full_name (khách hàng), title (phim) và seat_number. Chỉ lấy các vé có trạng thái 'Booked'.
select t.ticket_id,c.full_name,m.title,t.seat_number
from tickets as t inner join customers as c inner join movies as m inner join showtimes as s
on c.customer_id = t.customer_id and m.movie_id = s.movie_id and s.show_id = t.show_id
where status = 'Booked';

	-- Liệt kê tất cả các Phim (Movies) và start_time tương ứng của phim đó. Hiển thị cả những phim chưa có suất chiếu nào .
select m.title as movie, s.start_time
from movies as m left join showtimes as s
on m.movie_id = s.movie_id;

	-- Tính tổng số vé đã bán theo từng trạng thái (status). Kết quả gồm: status và Total_Tickets
select status, count(status) as Total_Tickets
from tickets
group by status ;

	-- Thống kê số lượng vé mà mỗi khách hàng đã đặt. Chỉ hiển thị full_name của những khách hàng đã đặt từ 2 vé trở lên
select c.full_name, count(t.status) as ordered_tickes
from customers as c inner join tickets as t
on c.customer_id = t.customer_id
group by c.full_name;


	-- Lấy thông tin các suất chiếu (show_id, room_name, ticket_price) có giá vé thấp hơn giá vé trung bình của tất cả các suất chiếu.
select show_id,room_name,ticket_price
from showtimes
where ticket_price < (
select avg(ticket_price)
from showtimes
);

	-- Hiển thị full_name và phone của những khách hàng đã từng mua vé xem phim 'Avatar 2'.
select c.full_name,c.phone
from customers as c inner join movies as m inner join showtimes as s inner join tickets as t
on c.customer_id = t.customer_id and m.movie_id = s.movie_id and s.show_id = t.show_id
where m.title = 'Avatar 2' and t.status = 'Booked';