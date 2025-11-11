CREATE TABLE book (
      book_id SERIAL PRIMARY KEY,
      title VARCHAR(255),
      author VARCHAR(100),
      genre VARCHAR(50),
      price DECIMAL(10,2),
      description TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO book (title, author, genre, price, description)
SELECT
    'Book ' || i,
    'Author ' || (i % 50),
    CASE WHEN i % 5 = 0 THEN 'Fantasy'
         WHEN i % 5 = 1 THEN 'Science'
         WHEN i % 5 = 2 THEN 'Romance'
         WHEN i % 5 = 3 THEN 'Thriller'
         ELSE 'History' END,
    (random() * 50 + 10)::DECIMAL(10,2),
    'This is a sample description number ' || i
FROM generate_series(1, 100000) AS s(i);
-- Yêu cầu
--Tạo các chỉ mục phù hợp để tối ưu truy vấn sau:
select * from book where author ILIKE '%Rowling%';
explain analyse select * from book where genre = 'Fantasy';
-- Thử nghiệm các loại chỉ mục khác nhau:
-- B-tree cho genre
-- GIN cho title hoặc description (phục vụ tìm kiếm full-text)
ALTER TABLE book ADD COLUMN document tsvector;
UPDATE book SET document = to_tsvector('english', title || ' ' || description);
CREATE INDEX idx_book_doc_gin ON book USING GIN(document);
--Tạo một Clustered Index (sử dụng lệnh CLUSTER) trên bảng book theo cột genre và kiểm tra sự khác biệt trong hiệu suất
CLUSTER book USING idx_book_genre;




