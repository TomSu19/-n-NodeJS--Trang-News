const express = require('express');
const session = require('express-session');
const mysql = require('mysql2');
const expressLayouts = require('express-ejs-layouts');
const path = require('path');
const multer = require('multer');

const app = express();


// 1. KẾT NỐI DATABASE
const db = mysql.createConnection({
    host: '127.0.0.1',
    user: 'root',
    password: '',
    database: 'doan_nodejs'
});

db.connect((err) => {
    if (err) { console.error('Lỗi kết nối MySQL:', err); return; }
    console.log('Kết nối MySQL thành công');
});


// 2. CẤU HÌNH HỆ THỐNG
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));
app.use(expressLayouts);
app.set('layout', 'layouts/main');

app.use(express.static(path.join(__dirname, 'public')));
app.use(express.urlencoded({ extended: true }));
app.use(express.json());

app.use(session({
    secret: 'bi-mat-cntt24c',
    resave: false,
    saveUninitialized: true,
    cookie: { maxAge: 3600000 }
}));


// 🔥 3. CẤU HÌNH UPLOAD ẢNH
const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, path.join(__dirname, 'public/uploads'));
    },
    filename: function (req, file, cb) {
        cb(null, Date.now() + path.extname(file.originalname));
    }
});
const upload = multer({ storage: storage });


// 4. MIDDLEWARE
const checkLogin = (req, res, next) => {
    if (req.session.user) return next();
    res.redirect('/login');
};

const checkAdmin = (req, res, next) => {
    if (req.session.user && req.session.user.role === 'admin') return next();
    res.send('<script>alert("Bạn không có quyền!"); window.location.href="/home";</script>');
};


// 5. TRANG CHỦ
app.get('/home', (req, res) => {
    const sql = `
        SELECT posts.*, 
               categories.name AS category_name,
               categories.slug AS category_slug
        FROM posts 
        JOIN categories ON posts.category_id = categories.id 
        ORDER BY created_at DESC LIMIT 6
    `;

    db.query(sql, (err, posts) => {
        res.render('index', {
            title: 'Trang chủ',
            posts,
            user: req.session.user || null
        });
    });
}); 
// 6. CHI TIẾT BÀI VIẾT
app.get('/post/:slug', (req, res) => {
    const sqlPost = `
        SELECT posts.*, users.username 
        FROM posts 
        JOIN users ON posts.user_id = users.id 
        WHERE slug = ?
    `;
    db.query(sqlPost, [req.params.slug], (err, result) => {
        if (err || result.length === 0) return res.send('Không tìm thấy');

        const post = result[0];

        const sqlRelated = `
            SELECT * FROM posts 
            WHERE category_id = ? AND id != ? LIMIT 3
        `;

        db.query(sqlRelated, [post.category_id, post.id], (err, relatedPosts) => {
            res.render('single', {
                title: post.title,
                post,
                relatedPosts,
                user: req.session.user || null
            });
        });
    });
});


// 7. AUTH
app.get('/register', (req, res) => {
    res.render('register', { title: 'Đăng ký', layout: false });
});

app.post('/register', (req, res) => {
    const { username, full_name, email, password, confirm_password } = req.body;

    if (password !== confirm_password) {
        return res.send('<script>alert("Mật khẩu không khớp");history.back();</script>');
    }

    const sql = `
        INSERT INTO users (username, full_name, email, password, role)
        VALUES (?, ?, ?, ?, "user")
    `;

    db.query(sql, [username, full_name, email, password], (err) => {
        if (err) return res.send('<script>alert("Email đã tồn tại");history.back();</script>');
        res.redirect('/login');
    });
});

app.get('/login', (req, res) => {
    res.render('login', { title: 'Đăng nhập', layout: false });
});

app.post('/login', (req, res) => {
    const { email, password } = req.body;

    db.query('SELECT * FROM users WHERE email=? AND password=?', [email, password], (err, results) => {
        if (results.length > 0) {
            req.session.user = results[0];
            res.redirect('/home');
        } else {
            res.send('<script>alert("Sai tài khoản");location.href="/login"</script>');
        }
    });
});

app.get('/logout', (req, res) => {
    req.session.destroy();
    res.redirect('/home');
});


// 8. THÊM BÀI VIẾT (UPLOAD ẢNH)
app.get('/add-post', checkLogin, (req, res) => {
    db.query('SELECT * FROM categories', (err, categories) => {
        res.render('add-post', { title: 'Thêm bài', categories, user: req.session.user });
    });
});

app.post('/add-post', checkLogin, upload.single('image'), (req, res) => {
    const { title, slug, summary, content, category_id } = req.body;
    const user_id = req.session.user.id;

    let image = null;
    if (req.file) image = req.file.filename;

    const sql = `
        INSERT INTO posts (title, slug, summary, content, category_id, user_id, image)
        VALUES (?, ?, ?, ?, ?, ?, ?)
    `;

    db.query(sql, [title, slug, summary, content, category_id, user_id, image], (err) => {
        if (err) throw err;
        res.redirect('/home');
    });
});


// 9. QUẢN LÝ BÀI
app.get('/manage-posts', checkAdmin, (req, res) => {
    const sql = `
        SELECT posts.*, users.username, categories.name as cat_name 
        FROM posts 
        JOIN users ON posts.user_id = users.id 
        JOIN categories ON posts.category_id = categories.id
    `;
    db.query(sql, (err, results) => {
        res.render('manage-posts', { title: 'Quản lý bài', posts: results, user: req.session.user });
    });
});

app.get('/delete-post/:id', checkAdmin, (req, res) => {
    db.query('DELETE FROM posts WHERE id=?', [req.params.id], () => {
        res.redirect('/manage-posts');
    });
});

app.get('/edit-post/:id', checkLogin, (req, res) => {
    const postId = req.params.id;

    // lấy bài viết
    db.query('SELECT * FROM posts WHERE id=?', [postId], (err, result) => {
        if (err || result.length === 0) return res.send('Không tìm thấy bài');

        const post = result[0];

        // lấy danh mục
        db.query('SELECT * FROM categories', (err, categories) => {
            res.render('edit-post', {
                title: 'Sửa bài viết',
                post,
                categories,
                user: req.session.user
            });
        });
    });
});
app.post('/update-post/:id', checkLogin, upload.single('image'), (req, res) => {
    const postId = req.params.id;
    const { title, slug, summary, content, category_id } = req.body;

    let sql = '';
    let params = [];

    // nếu có upload ảnh mới
    if (req.file) {
        sql = `
            UPDATE posts 
            SET title=?, slug=?, summary=?, content=?, category_id=?, image=? 
            WHERE id=?
        `;
        params = [title, slug, summary, content, category_id, req.file.filename, postId];
    } else {
        sql = `
            UPDATE posts 
            SET title=?, slug=?, summary=?, content=?, category_id=? 
            WHERE id=?
        `;
        params = [title, slug, summary, content, category_id, postId];
    }

    db.query(sql, params, (err) => {
        if (err) throw err;
        res.redirect('/manage-posts');
    });
});
// 10. DANH MỤC
app.get('/manage-categories', checkAdmin, (req, res) => {
    db.query('SELECT * FROM categories', (err, results) => {
        res.render('manage-categories', { title: 'Danh mục', categories: results, user: req.session.user });
    });
});

app.post('/add-category', checkAdmin, (req, res) => {
    db.query('INSERT INTO categories (name, slug) VALUES (?, ?)', [req.body.name, req.body.slug], () => {
        res.redirect('/manage-categories');
    });
});

app.get('/contact', (req, res) => {
    res.render('contact', { 
        title: 'Liên hệ', 
        user: req.session.user || null 
    });
});
// THÊM DANH MỤC
app.post('/add-category', checkAdmin, (req, res) => {
    const { name, slug } = req.body;

    if (!name || !slug) {
        return res.send('<script>alert("Thiếu dữ liệu!");history.back();</script>');
    }

    const sql = 'INSERT INTO categories (name, slug) VALUES (?, ?)';

    db.query(sql, [name, slug], (err) => {
        if (err) {
            console.error(err);
            return res.send('<script>alert("Slug đã tồn tại!");history.back();</script>');
        }

        res.redirect('/manage-categories');
    });
});
// cập nhật danh muc
app.post('/update-category', checkAdmin, (req, res) => {
    const { id, name, slug } = req.body;

    const sql = 'UPDATE categories SET name=?, slug=? WHERE id=?';

    db.query(sql, [name, slug, id], (err) => {
        if (err) throw err;

        res.redirect('/manage-categories');
    });
});
//  QUẢN LÝ CONTACT
app.get('/manage-contacts', checkAdmin, (req, res) => {
    db.query('SELECT * FROM contacts ORDER BY created_at DESC', (err, results) => {
        if (err) throw err;
        res.render('manage-contacts', { 
            title: 'Quản lý liên hệ', 
            contacts: results, 
            user: req.session.user 
        });
    });
});
// QUẢN LÝ NGƯỜI DÙNG
app.get('/manage-users', checkAdmin, (req, res) => {
    const sql = 'SELECT id, username, full_name, email, role FROM users';

    db.query(sql, (err, users) => {
        if (err) throw err;

        res.render('manage-users', {
            title: 'Quản lý người dùng',
            users: users,
            user: req.session.user
        });
    });
});
// THÊM NGƯỜI DÙNG
app.post('/add-user', checkAdmin, (req, res) => {
    const { username, full_name, email, password, role } = req.body;

    // kiểm tra dữ liệu
    if (!username || !email || !password) {
        return res.send('<script>alert("Thiếu thông tin!");history.back();</script>');
    }

    const sql = `
        INSERT INTO users (username, full_name, email, password, role)
        VALUES (?, ?, ?, ?, ?)
    `;

    db.query(sql, [username, full_name, email, password, role], (err) => {
        if (err) {
            console.error(err);
            return res.send('<script>alert("Email hoặc username đã tồn tại!");history.back();</script>');
        }

        res.redirect('/manage-users');
    });
});
// cập nhật user
app.post('/update-user', checkAdmin, (req, res) => {
    const { id, username, full_name, email, role } = req.body;

    db.query(
        'UPDATE users SET username=?, full_name=?, email=?, role=? WHERE id=?',
        [username, full_name, email, role, id],
        (err) => {
            if (err) throw err;
            res.redirect('/manage-users');
        }
    );
});
app.get('/delete-user/:id', checkAdmin, (req, res) => {

    // Không cho xóa chính mình
    if (req.params.id == req.session.user.id) {
        return res.send('Không thể tự xóa chính mình!');
    }

    const sql = 'DELETE FROM users WHERE id = ?';

    db.query(sql, [req.params.id], (err) => {
        if (err) throw err;

        res.redirect('/manage-users');
    });
});

//  TÌM KIẾM BÀI VIẾT
app.get('/search', (req, res) => {
    const keyword = req.query.q;

    if (!keyword) {
        return res.redirect('/home');
    }

    const sql = `
        SELECT posts.*, categories.name AS category_name 
        FROM posts
        JOIN categories ON posts.category_id = categories.id
        WHERE posts.title LIKE ? OR posts.summary LIKE ?
        ORDER BY created_at DESC
    `;

    const searchValue = `%${keyword}%`;

    db.query(sql, [searchValue, searchValue], (err, results) => {
        if (err) throw err;

        res.render('search', {
            title: 'Kết quả tìm kiếm',
            posts: results,
            keyword,
            user: req.session.user || null
        });
    });
});
// LỌC BÀI VIẾT THEO DANH MỤC
app.get('/category/:slug', (req, res) => {
    const slug = req.params.slug;

    const sql = `
        SELECT posts.*, 
               categories.name AS category_name,
               categories.slug AS category_slug
        FROM posts
        JOIN categories ON posts.category_id = categories.id
        WHERE categories.slug = ?
        ORDER BY posts.created_at DESC
    `;

    db.query(sql, [slug], (err, posts) => {
        if (err) throw err;

        res.render('category', {
            title: 'Danh mục',
            posts,
            user: req.session.user || null
        });
    });
});
// 11. SERVER
app.get('/', (req, res) => res.redirect('/home'));

const PORT = 3000;
app.listen(PORT, () => {
    console.log(`Server chạy tại http://localhost:${PORT}`);
});