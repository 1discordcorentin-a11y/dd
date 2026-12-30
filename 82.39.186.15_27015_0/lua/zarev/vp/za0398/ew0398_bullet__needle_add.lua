-- oink.industries
-- lua source: lua/zarev/vp/za0398/ew0398_bullet__needle_add.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = (D[8][1] * D[8][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[8][3], D[8][3], r7)
			r7 = sqrt(r5)
			r9 = fma(D[9][3], D[9][3], r8)
			r8 = mn(0.0, r4)
			r10 = sqrt(r9)
			r11 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r11)
			r12 = (r8 + (-0.0))
			r8 = clamp(r12, 0.0, 1.0)
			r12 = (r7 > 0.0)
			r7 = (r8 + r2)
			r8 = (r10 > 0.0)
			r10 = (r6 > 0.0)
			r6 = D[10][3]
			if r12 then
				r2 = rsq(r5)
				r5 = r2
			else
				r5 = 0
			end
			r2 = r5
			if (not r12) then
				r2 = 0
			end
			K[25] = r2
			if r8 then
				r5 = rsq(r9)
				r9 = r5
			else
				r9 = 0
			end
			r5 = r9
			if r10 then
				r13 = rsq(r11)
				r6 = r13
			end
			r13 = r6
			if r12 then
				r6 = (r2 * D[8][1])
				K[14] = r6
			else
				K[14] = 0
			end
			if r12 then
				r6 = (r2 * D[9][1])
				K[30] = r6
			else
				K[30] = 0
			end
			if r8 then
				r6 = (r9 * D[8][2])
				r11 = r6
			else
				r11 = 0
			end
			K[29] = r11
			if r8 then
				r11 = (r9 * D[9][2])
				r6 = r11
			else
				r6 = 0
			end
			K[12] = r6
			if r12 then
				r12 = (r2 * D[10][1])
				K[25] = r12
			end
			if r8 then
				r12 = (r9 * D[10][2])
				r5 = r12
			end
			K[22] = r5
			if (not r8) then
				K[22] = 0
			end
			if (not r8) then
				K[12] = 0
			end
			if (not r8) then
				K[29] = 0
			end
			if (not r10) then
				r13 = 0
			end
			K[13] = r13
			if r10 then
				r8 = (r13 * D[8][3])
				K[11] = r8
			else
				K[11] = 0
			end
			if r10 then
				r8 = (r13 * D[9][3])
				K[7] = r8
			else
				K[7] = 0
			end
			if r10 then
				r10 = (r13 * D[10][3])
				K[13] = r10
			end
			r10 = (1.0 / r3)
			r3 = (r1 * r10)
			r10 = A.RandomAttr[2]
			r13 = A.RandomAttr[3]
			r8 = (r4 + r10)
			r5 = (r10 + r13)
			r12 = (r4 + r13)
			r9 = fma(r8, 0.5, (-0.5))
			r8 = fma(r5, 0.5, (-0.5))
			r5 = fma(r12, 0.5, (-0.5))
			r12 = (r4 * 2.0)
			r2 = floor(r12)
			r12 = (r3 + (-0.17000000178813934))
			r6 = (r10 * 2.0)
			r11 = floor(r6)
			r6 = (r2 < 0.0)
			r14 = (r6 and 1.0 or 0.0)
			r6 = fma(0.54545457008456411, r12, 0.73000001907348633)
			r15 = fma(1.1818176030127439, r12, 0.9100000262260437)
			r16 = fma(0.54545457008456411, r12, 0.73000001907348633)
			r12 = (r2 > 0.0)
			r2 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r17 = (r3 + (-0.60000002384185791))
			r18 = (0.0 - r14)
			r14 = (r18 + r2)
			r18 = (r13 * 2.0)
			r2 = floor(r18)
			r18 = fma(r12, 1.4117647471312418, 0.49000000953674316)
			r19 = fma(r12, 2.4705883074796731, 0.49000000953674316)
			r20 = fma(r12, 1.4117647471312418, 0.49000000953674316)
			r12 = (r3 + (-0.2800000011920929))
			r21 = (r3 + (-0.40000000596046448))
			r22 = fma((-0.85714297878500167), r17, 0.23000000417232513)
			r23 = fma(0.053857059532273786, r17, 1.1262600421905518)
			r24 = fma((-0.85714297878500167), r17, 0.23000000417232513)
			r17 = fma((-0.5), r12, 0.79000002145767212)
			r25 = fma(0.33333399560713783, r12, 1.0399999618530273)
			r26 = fma((-0.5), r12, 0.79000002145767212)
			r12 = fma((-3.8750012107195992), r21, 0.73000001907348633)
			r27 = fma(0.49999962747089244, r21, 1.0800000429153442)
			r28 = fma((-3.8750012107195992), r21, 0.73000001907348633)
			r21 = (r3 + (-0.47999998927116394))
			r29 = (r11 < 0.0)
			r30 = (r29 and 1.0 or 0.0)
			r29 = (r3 + (-0.74000000953674316))
			r31 = (r11 > 0.0)
			r11 = (r31 and 1.0 or 0.0)
			r31 = (r2 < 0.0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = (r9 * 0)
			r9 = (r2 > 0.0)
			r2 = (r9 and 1.0 or 0.0)
			r9 = (r8 * 0)
			r8 = (0.0 - r30)
			r30 = (r8 + r11)
			r8 = (r5 * 0)
			r5 = fma((-1.5833327331478468), r21, 0.41999998688697815)
			r11 = fma(0.052166963489433706, r21, 1.1200000047683716)
			r33 = fma((-1.5833327331478468), r21, 0.41999998688697815)
			r21 = fma(r29, (-0.42307693630280624), 0.10999999940395355)
			r34 = fma(r29, 0.062307488452745891, 1.1338000297546387)
			r35 = fma(r29, (-0.42307693630280624), 0.10999999940395355)
			r29 = (0.0 - r32)
			r32 = (r29 + r2)
			r2 = fma(r31, 2.0, 0)
			r31 = (r3 >= 0)
			r29 = (r31 and 1.0 or 0.0)
			r31 = fma(r9, 2.0, 0)
			r9 = fma(r8, 2.0, 0)
			r8 = (r3 >= 0.17000000178813934)
			r36 = (r8 and 1.0 or 0.0)
			r8 = fma(r29, (-0.49000000953674316), 0.49000000953674316)
			r37 = (0.0 - r36)
			r38 = fma(r29, r37, r29)
			r37 = fma(r29, (-0.49000000953674316), 0.49000000953674316)
			r39 = (r3 >= 0.2800000011920929)
			r40 = (r39 and 1.0 or 0.0)
			r39 = fma(r19, r38, r8)
			r8 = fma(r29, (-0.49000000953674316), 0.49000000953674316)
			r29 = fma(r18, r38, r37)
			r37 = (0.0 - r40)
			r18 = fma(r36, r37, r36)
			r37 = (r3 >= 0.40000000596046448)
			r36 = (r37 and 1.0 or 0.0)
			r37 = fma(r20, r38, r8)
			r38 = fma(r6, r18, r29)
			r6 = (0.0 - r36)
			r29 = fma(r40, r6, r40)
			r40 = fma(r15, r18, r39)
			r39 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r6 = A.InitRotateAttr[3]
			r8 = (r30 * 0)
			r30 = (r14 * 0)
			r14 = fma(r16, r18, r37)
			r37 = fma(r17, r29, r38)
			r17 = (r2 * r8)
			r38 = fma(r25, r29, r40)
			r40 = fma(r26, r29, r14)
			r26 = (r32 * 0)
			r32 = fma(r17, (-2.0), r2)
			r17 = (r31 * r26)
			r2 = (r8 * r39)
			r8 = (r30 * r6)
			r29 = (r26 * r15)
			r26 = (r1 + D[2][4])
			r14 = fma(r17, (-2.0), r31)
			r17 = fma(r2, (-2.0), r39)
			r39 = fma(r8, (-2.0), r6)
			r6 = fma(r29, (-2.0), r15)
			r15 = (r9 * r30)
			r30 = (r3 >= 0.47999998927116394)
			r29 = (r30 and 1.0 or 0.0)
			r30 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r2 = A.LocalVecAttr[3]
			r31 = fma(r15, (-2.0), r9)
			r15 = (0.0 - r29)
			r9 = fma(r36, r15, r36)
			r36 = fma(r12, r9, r37)
			r12 = fma(r27, r9, r38)
			r27 = fma(r28, r9, r40)
			r28 = (r4 + (-0.5))
			r4 = (r10 + (-0.5))
			r10 = ((-0.41503749927884381) * r26)
			r40 = exp2(r10)
			r10 = fma((-3.4760594464519032), r40, 3.4760594464519032)
			r40 = (0.0 - r10)
			r10 = (r40 + r26)
			r40 = (r10 * 4)
			r10 = (r40 * 0)
			r40 = (r10 * 0)
			r9 = (r10 * (-1))
			r38 = (r10 * 0)
			r10 = ((-0.41503749927884381) * r26)
			r26 = exp2(r10)
			r10 = fma(r26, (-4), 4)
			r26 = fma(r4, 3.1415927410125732, r6)
			r6 = A.ScaleAttr[4]
			r4 = (r3 >= 0.60000002384185791)
			r37 = (r4 and 1.0 or 0.0)
			r4 = fma(r28, 0, r17)
			r17 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r25 = fma(r10, r30, r40)
			r30 = fma(r10, r8, r9)
			r8 = (0.0 - r37)
			r9 = fma(r29, r8, r29)
			r29 = (r13 + (-0.5))
			r13 = fma(r5, r9, r36)
			r36 = fma(r11, r9, r12)
			r12 = (r3 >= 0.74000000953674316)
			r11 = (r12 and 1.0 or 0.0)
			r12 = fma(r33, r9, r27)
			r9 = fma(r29, 0, r39)
			r39 = (0.0 - r11)
			r29 = fma(r37, r39, r37)
			r37 = fma(r10, r2, r38)
			r10 = fma(r14, r1, r26)
			r26 = fma(r32, r1, r4)
			r4 = fma(r23, r29, r36)
			r23 = fma(r30, r6, r28)
			r30 = fma(r24, r29, r12)
			r12 = fma(r31, r1, r9)
			r1 = fma(r25, r6, r17)
			r17 = fma(r22, r29, r13)
			r13 = fma(r37, r6, r15)
			r37 = (r3 >= 1)
			r3 = (r37 and 1.0 or 0.0)
			r37 = (0.0 - r3)
			r6 = fma(r11, r37, r11)
			r37 = fma(r21, r6, r17)
			r17 = fma(r34, r6, r4)
			r4 = fma(r35, r6, r30)
			r30 = A.ScaleAttr[2]
			r6 = fma(r3, 0, r37)
			r37 = cos(r12)
			r35 = fma(r3, 1.1499999761581421, r17)
			r17 = sin(r26)
			r34 = (r1 * D[6][1])
			r21 = cos(r26)
			r26 = (r1 * D[4][1])
			r11 = cos(r10)
			r15 = fma(r3, 0, r4)
			r3 = sin(r10)
			r10 = (r1 * D[5][1])
			r1 = A.ScaleAttr[3]
			r4 = fma(r23, D[6][2], r34)
			r34 = fma(r23, D[4][2], r26)
			r26 = fma(r23, D[5][2], r10)
			K[19] = (r37 * r21)
			r23 = (r17 * r11)
			r10 = (r21 * r11)
			K[18] = (r37 * r11)
			r11 = (r21 * r3)
			K[15] = (r37 * r17)
			r21 = (r17 * r3)
			K[26] = (r37 * r3)
			r37 = (r35 * r30)
			r30 = (r7 * r6)
			r6 = sin(r12)
			r12 = fma(r13, D[6][3], r4)
			r4 = fma(r13, D[4][3], r34)
			r34 = fma(r13, D[5][3], r26)
			K[10] = fma(r6, r10, r21)
			r26 = (0.0 - r11)
			K[9] = fma(r6, r23, r26)
			K[8] = (r37 * D[3][3])
			r37 = (r15 * r1)
			K[27] = (r30 * D[3][2])
			r30 = (0.0 - r23)
			K[21] = fma(r6, r11, r30)
			K[28] = fma(r6, r21, r10)
			K[23] = (r37 * D[3][4])
			K[24] = (0.0 - r6)
			K[20] = (r4 + D[4][4])
			K[17] = (r34 + D[5][4])
			K[16] = (r12 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 1, r6)
			r6 = (K[8] * r5)
			r5 = (K[27] * r8)
			r8 = (r6 * K[24])
			r9 = (K[23] * r7)
			r7 = (r6 * K[19])
			r10 = fma(r5, K[18], r8)
			r8 = (r6 * K[15])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[10], r7)
			r7 = fma(K[26], r9, r10)
			r10 = fma(r5, K[9], r8)
			r8 = fma(0.0, r5, r11)
			r5 = fma(K[21], r9, r6)
			r6 = (0.0 + r7)
			r7 = fma(K[28], r9, r10)
			r10 = fma(0.0, r9, r8)
			r9 = (0.0 + r5)
			r5 = (r6 * K[14])
			r8 = (r6 * K[30])
			r11 = (0.0 + r7)
			r7 = (r6 * K[25])
			r6 = fma(r9, K[29], r5)
			r5 = fma(r9, K[12], r8)
			r8 = fma(r9, K[22], r7)
			r7 = fma(r11, K[11], r6)
			r6 = (r10 + 1.0)
			r10 = fma(r11, K[7], r5)
			r5 = fma(r11, K[13], r8)
			r11 = fma(K[20], r6, r7)
			r7 = fma(K[17], r6, r10)
			r10 = fma(K[16], r6, r5)
			r6 = (r11 * W[0][1])
			r5 = (r11 * W[1][1])
			r8 = fma(r7, W[0][2], r6)
			r6 = (r11 * W[2][1])
			r9 = fma(r7, W[1][2], r5)
			r5 = fma(r10, W[0][3], r8)
			r8 = fma(r7, W[2][2], r6)
			r6 = fma(r10, W[1][3], r9)
			r9 = (r5 + W[0][4])
			r5 = fma(r10, W[2][3], r8)
			r8 = (r6 + W[1][4])
			r6 = (r5 + W[2][4])
			r5 = (r9 * W[7][1])
			r12 = (r9 * W[6][1])
			r9 = (r6 + 1)
			r6 = fma(r8, W[7][2], r5)
			r5 = fma(r8, W[6][2], r12)
			r8 = (r11 * W[3][1])
			r12 = fma(r9, W[7][3], r6)
			r6 = fma(r9, W[6][3], r5)
			r5 = fma(r7, W[3][2], r8)
			r8 = fma(r10, W[3][3], r5)
			r5 = (r8 + W[3][4])
			r8 = (r11 * W[11][1])
			r9 = fma(r5, W[7][4], r12)
			r12 = (1.0 / r9)
			r9 = (r11 * W[8][1])
			r13 = fma(r7, W[11][2], r8)
			r8 = fma(r5, W[6][4], r6)
			r5 = (r11 * W[9][1])
			r11 = fma(r7, W[8][2], r9)
			r9 = fma(r10, W[11][3], r13)
			r13 = fma(r7, W[9][2], r5)
			r5 = fma(r10, W[8][3], r11)
			r11 = (r8 * r12)
			r8 = (r9 + W[11][4])
			r3 = r8
			r9 = fma(r10, W[9][3], r13)
			r10 = (r5 + W[8][4])
			r5 = (r9 + W[9][4])
			r2 = r10
			r10 = (r11 * r8)
			r4 = r5
			r1 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

