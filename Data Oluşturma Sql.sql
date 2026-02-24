-- =============================================================
-- PideMaster Optimize Edilmiş Veri Scripti v3.0
-- =============================================================

-- 1. TEMİZLİK
TRUNCATE TABLE OrderItems, Orders, Rota, Recipe, Inventory, Items, Ingredients, Shift, Staff, Address, Customers RESTART IDENTITY CASCADE;

-- 2. SABİT VERİLER (MENÜ & STOK - AYNI)
INSERT INTO Ingredients (name, unit_type, cost_per_unit) VALUES
('Un (Ozel Pidelik)', 'kg', 28.00), ('Su', 'lt', 2.00), ('Sut', 'lt', 35.00), ('Sivi Yag', 'lt', 45.00), ('Maya (Instant)', 'kg', 150.00), ('Tuz', 'kg', 10.00), 
('Dana Kiyma', 'kg', 450.00), ('Dana Kusbasi', 'kg', 550.00), ('Tereyagi', 'kg', 350.00), ('Kolot Peyniri', 'kg', 320.00), ('Kasar Peyniri', 'kg', 290.00), 
('Mozzarella', 'kg', 350.00), ('Yumurta', 'adet', 5.00), ('Kuru Sogan', 'kg', 15.00), ('Domates', 'kg', 30.00), ('Yesil Biber', 'kg', 40.00), ('Maydanoz', 'kg', 50.00),
('Lahmacun (Hazir)', 'adet', 40.00), ('Cig Kofte Porsiyon', 'adet', 50.00), ('Icli Kofte', 'adet', 30.00), ('Coban Salata (Paket)', 'adet', 40.00),
('Sutlac', 'adet', 45.00), ('Baklava', 'adet', 40.00), ('Kunefe (Hazir)', 'adet', 50.00), ('Kadayif', 'adet', 40.00),
('Ayran 33cl', 'adet', 15.00), ('Ayran 1.5L', 'adet', 30.00), ('Salgam 33cl', 'adet', 15.00), ('Salgam 1.5L', 'adet', 30.00),
('Kola 33cl', 'adet', 20.00), ('Kola 1.5L', 'adet', 40.00), ('Maden Suyu', 'adet', 10.00);

INSERT INTO Inventory (ingredient_id, quantity_on_hand) SELECT ingredient_id, 100.0 FROM Ingredients;

INSERT INTO Items (name, description, price, category, is_active) VALUES
('Bafra Pidesi', 'Ince hamur, kiymali, tereyagli', 195.00, 'Ozel Pide', TRUE), ('Trabzon Pidesi', 'Kolot peynirli ve yumurtali', 240.00, 'Ozel Pide', TRUE),
('Etli Ekmek', 'Konya usulu incecik', 225.00, 'Ozel Pide', TRUE), ('Hacapuri', 'Gurcu usulu peynir havuzu', 240.00, 'Ozel Pide', TRUE),
('Kiymali Pide', 'Klasik lezzet', 240.00, 'Imza Pide', TRUE), ('Kasarli Pide', 'Bol kasarli', 225.00, 'Imza Pide', TRUE),
('Kiymali Kasarli', 'Karisik lezzet', 255.00, 'Imza Pide', TRUE), ('Kusbasi Kasarli', 'Et ve peynir uyumu', 225.00, 'Imza Pide', TRUE),
('Lahmacun', 'Ince hamur acili', 120.00, 'Yan Urun', TRUE), ('Cig Kofte', 'Marul ve limon ile', 140.00, 'Yan Urun', TRUE),
('Icli Kofte', 'Kizarmis', 100.00, 'Yan Urun', TRUE), ('Coban Salata', 'Taze mevsim yesillikleri', 140.00, 'Yan Urun', TRUE),
('Sutlac', 'Firinlanmis', 120.00, 'Tatli', TRUE), ('Baklava', 'Fistikli', 100.00, 'Tatli', TRUE),
('Kunefe', 'Hatay usulu', 140.00, 'Tatli', TRUE), ('Kadayif', 'Serbetli', 100.00, 'Tatli', TRUE),
('Ayran (33cl)', 'Yayik', 60.00, 'Icecek', TRUE), ('Ayran (1.5L)', 'Aile boyu', 120.00, 'Icecek', TRUE),
('Salgam (33cl)', 'Acili/Acisiz', 60.00, 'Icecek', TRUE), ('Salgam (1.5L)', 'Aile boyu', 120.00, 'Icecek', TRUE),
('Kola (33cl)', 'Kutu', 60.00, 'Icecek', TRUE), ('Kola (1.5L)', 'Sise', 120.00, 'Icecek', TRUE), ('Maden Suyu', 'Dogal', 40.00, 'Icecek', TRUE);

INSERT INTO Recipe (item_id, ingredient_id, quantity_required) VALUES (1, 1, 0.110), (1, 7, 0.090), (9, 18, 1.0);

-- 3. MÜŞTERİLER (AÇILIŞTAN BİRAZ ÖNCE KAYIT OLANLAR OLSUN Kİ İLK GÜN SİPARİŞ GELEBİLSİN)
DO $$
DECLARE
    first_names text[] := ARRAY['Ahmet', 'Mehmet', 'Ayse', 'Fatma', 'Mustafa', 'Kemal', 'Zeynep', 'Elif', 'Can', 'Cem', 'Burak', 'Busra', 'Deniz', 'Derya', 'Emre', 'Eren', 'Gamze', 'Gokhan', 'Hakan', 'Hande', 'Irem', 'Kaan', 'Leyla', 'Mert', 'Murat', 'Nazli', 'Oguz', 'Omer', 'Pinar', 'Selin', 'Serkan', 'Sinem', 'Tolga', 'Umut'];
    last_names text[] := ARRAY['Yilmaz', 'Kaya', 'Demir', 'Celik', 'Sahin', 'Yildiz', 'Yildirim', 'Ozturk', 'Aydin', 'Ozdemir', 'Arslan', 'Dogan', 'Kilic', 'Aslan', 'Cetin', 'Kara', 'Koc', 'Kurt', 'Ozkan', 'Simsek', 'Polat', 'Korkmaz', 'Ozcan', 'Cakir', 'Erdogan', 'Yavuz', 'Guler', 'Ucar', 'Acikgoz', 'Mutlu', 'Sen', 'Aksoy', 'Kocaman', 'Turan'];
    districts text[] := ARRAY['100. Yil', 'Isci Bloklari', 'Cukurambar', 'ODTU Kampusu'];
    streets_100yil text[] := ARRAY['1516. Cadde', '1534. Sokak', 'Ogretmenler Caddesi', '1524. Sokak', '1514. Sokak'];
    streets_isci text[] := ARRAY['1516. Cadde', 'Muhsin Yazicioglu Cd.', '1505. Sokak', '1428. Cadde'];
    streets_cukur text[] := ARRAY['1425. Cadde', 'Kizilirmak Cd.', 'Muhsin Yazicioglu Cd.', 'Ufuk Universitesi Cd.'];
    streets_odtu text[] := ARRAY['Kampus Yolu', 'Yurtlar Bolgesi', 'Teknokent A Blok', 'Lojmanlar', 'Fizik Bolumu Onu'];

    _fname text; _lname text; _email text; _phone text; _dist text; _street text; _cust_created_at TIMESTAMP; _new_cust_id INT; i INT;
BEGIN
    FOR i IN 1..34 LOOP
        _fname := first_names[1 + floor(random() * array_length(first_names, 1))::int];
        _lname := last_names[1 + floor(random() * array_length(last_names, 1))::int];
        _email := lower(_fname) || '.' || lower(_lname) || floor(random()*100)::text || '@mail.com';
        _phone := '555' || (floor(random() * (9999999 - 1000000 + 1) + 1000000)::int)::text;

        -- DÜZELTME: Kayıtlar 25 Ekim - 20 Kasım arasında olsun ki 1 Kasım'da hazır müşterimiz olsun.
        _cust_created_at := date '2025-10-25' + (floor(random() * 25)::int) + (random() * interval '10 hours');

        INSERT INTO Customers (first_name, last_name, phone_number, email, created_at)
        VALUES (_fname, _lname, _phone, _email, _cust_created_at)
        RETURNING customer_id INTO _new_cust_id;

        _dist := districts[1 + floor(random() * array_length(districts, 1))::int];
        IF _dist = '100. Yil' THEN _street := streets_100yil[1 + floor(random() * array_length(streets_100yil, 1))::int];
        ELSIF _dist = 'Isci Bloklari' THEN _street := streets_isci[1 + floor(random() * array_length(streets_isci, 1))::int];
        ELSIF _dist = 'Cukurambar' THEN _street := streets_cukur[1 + floor(random() * array_length(streets_cukur, 1))::int];
        ELSE _street := streets_odtu[1 + floor(random() * array_length(streets_odtu, 1))::int]; END IF;

        INSERT INTO Address (customer_id, address_title, city, district, street, building_no, floor_no)
        VALUES (_new_cust_id, 'Ev', 'Ankara', _dist, _street, (floor(random()*50)+1)::text, (floor(random()*10)+1)::text);
    END LOOP;
END $$;

-- 4. HIZLI SİPARİŞ OLUŞTURMA (SONSUZ DÖNGÜSÜZ)
DO $$
DECLARE
    _curr_date DATE := '2025-11-01';
    _end_date DATE := '2025-11-30';
    _daily_order_count INT;
    _order_time TIME;
    _full_order_datetime TIMESTAMP;
    _delivery_datetime TIMESTAMP;
    _cust_record RECORD;
    _addr_id INT; _dist_for_time VARCHAR; _base_delivery_min INT; _delay_min INT;
    _order_id INT; _item_id INT; _price DECIMAL; _total_amount DECIMAL; _qty INT;
    i INT; k INT; _rand_prob FLOAT;
BEGIN
    WHILE _curr_date <= _end_date LOOP
        _daily_order_count := floor(random() * 11 + 20)::int;

        FOR i IN 1.._daily_order_count LOOP
            -- A) SAAT SEÇİMİ
            _rand_prob := random();
            IF _rand_prob < 0.35 THEN _order_time := TIME '12:00:00' + (random() * interval '2 hours');
            ELSIF _rand_prob < 0.70 THEN _order_time := TIME '19:00:00' + (random() * interval '2 hours');
            ELSE IF random() < 0.2 THEN _order_time := TIME '11:00:00' + (random() * interval '1 hour');
                 ELSE _order_time := TIME '14:00:00' + (random() * interval '5 hours'); END IF;
            END IF;
            _full_order_datetime := _curr_date + _order_time;

            -- B) MÜŞTERİ SEÇİMİ (KRİTİK DÜZELTME)
            -- WHILE Döngüsü YERİNE sadece uygun müşterileri filtreleyip seçiyoruz.
            -- Bu sorgu, O AN kayıtlı olan müşterilerden rastgele birini anında getirir.
            SELECT customer_id INTO _cust_record FROM Customers 
            WHERE created_at < _full_order_datetime 
            ORDER BY RANDOM() LIMIT 1;

            -- Eğer o tarihte kayıtlı müşteri varsa siparişi oluştur (Yoksa atla)
            IF _cust_record IS NOT NULL THEN
                
                SELECT address_id, district INTO _addr_id, _dist_for_time FROM Address WHERE customer_id = _cust_record.customer_id LIMIT 1;

                -- C) TESLİMAT SÜRESİ
                IF _dist_for_time = '100. Yil' THEN _base_delivery_min := floor(random()*11 + 20);
                ELSIF _dist_for_time = 'Isci Bloklari' THEN _base_delivery_min := floor(random()*11 + 25);
                ELSIF _dist_for_time = 'Cukurambar' THEN _base_delivery_min := floor(random()*11 + 30);
                ELSE _base_delivery_min := floor(random()*16 + 30); END IF;

                IF (_order_time >= '12:00:00' AND _order_time < '14:00:00') OR (_order_time >= '19:00:00' AND _order_time < '21:00:00') THEN
                    _delay_min := floor(random()*11 + 10);
                ELSE _delay_min := 0; END IF;

                _delivery_datetime := _full_order_datetime + ((_base_delivery_min + _delay_min) || ' minutes')::interval;

                -- D) SİPARİŞ BAŞLIĞI
                INSERT INTO Orders (customer_id, address_id, order_date, delivery_time, total_price, status)
                VALUES (_cust_record.customer_id, _addr_id, _full_order_datetime, _delivery_datetime, 0, 'Delivered')
                RETURNING order_id INTO _order_id;

                -- E) SİPARİŞ İÇERİĞİ
                _total_amount := 0;
                FOR k IN 1..(floor(random() * 4 + 1)::int) LOOP
                    SELECT item_id, price INTO _item_id, _price FROM Items ORDER BY RANDOM() LIMIT 1;
                    _qty := floor(random() * 2 + 1)::int;
                    INSERT INTO OrderItems (order_id, item_id, quantity, unit_price)
                    VALUES (_order_id, _item_id, _qty, _price);
                    _total_amount := _total_amount + (_price * _qty);
                END LOOP;

                UPDATE Orders SET total_price = _total_amount WHERE order_id = _order_id;
            END IF;
        END LOOP;
        _curr_date := _curr_date + 1;
    END LOOP;
END $$;