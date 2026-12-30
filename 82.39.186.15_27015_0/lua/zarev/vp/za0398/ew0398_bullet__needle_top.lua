-- oink.industries
-- lua source: lua/zarev/vp/za0398/ew0398_bullet__needle_top.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r6)
			r9 = mn(0.0, r4)
			r10 = sqrt(r8)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r5 > 0.0)
			r5 = (r10 > 0.0)
			if r11 then
				r10 = rsq(r2)
				r2 = r10
			else
				r2 = 0
			end
			r10 = r2
			if (not r11) then
				r10 = 0
			end
			K[12] = r10
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if r5 then
				r13 = rsq(r8)
				r8 = r13
			else
				r8 = 0
			end
			r13 = r8
			if r11 then
				r8 = (r10 * D[8][1])
				K[22] = r8
			else
				K[22] = 0
			end
			if r11 then
				r8 = (r10 * D[9][1])
				K[16] = r8
			else
				K[16] = 0
			end
			if r12 then
				r8 = (r6 * D[8][2])
				r14 = r8
			else
				r14 = 0
			end
			K[13] = r14
			if r12 then
				r14 = (r6 * D[9][2])
				r8 = r14
			else
				r8 = 0
			end
			r14 = (r9 + r7)
			K[27] = r8
			if r11 then
				r11 = (r10 * D[10][1])
				K[12] = r11
			end
			if r12 then
				r11 = (r6 * D[10][2])
				r2 = r11
			end
			K[26] = r2
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[27] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r5) then
				r13 = 0
			end
			K[24] = r13
			if r5 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[25] = r2
			if r5 then
				r2 = (r13 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r5 then
				r2 = (r13 * D[10][3])
				K[24] = r2
			end
			if (not r5) then
				K[25] = 0
			end
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r13 = (r4 + r5)
			r12 = (r5 + r2)
			r11 = (r4 + r2)
			r6 = fma(r13, 0.5, (-0.5))
			r13 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r10 = floor(r11)
			r11 = (r10 < 0.0)
			r8 = (r11 and 1.0 or 0.0)
			r11 = (r10 > 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r2 * 2.0)
			r9 = (0.0 - r8)
			r8 = (r9 + r10)
			r10 = (r5 * 2.0)
			r9 = floor(r11)
			r11 = floor(r10)
			r10 = (r3 + 0)
			r7 = (r3 + (-0.40000000596046448))
			r15 = (r6 * 0)
			r6 = fma(r10, 1.4117647471312418, 0.49000000953674316)
			r16 = (r3 + (-0.60000002384185791))
			r17 = fma(r10, 2.4705883074796731, 0.49000000953674316)
			r18 = fma(r10, 1.4117647471312418, 0.49000000953674316)
			r10 = fma((-3.8750012107195992), r7, 0.73000001907348633)
			r19 = fma(0.49999962747089244, r7, 1.0800000429153442)
			r20 = fma((-3.8750012107195992), r7, 0.73000001907348633)
			r7 = fma(r16, 0.053857059532273786, 1.1262600421905518)
			r21 = (r11 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r13 * 0)
			r13 = (r11 > 0.0)
			r11 = (r13 and 1.0 or 0.0)
			r13 = fma(r16, (-0.85714297878500167), 0.23000000417232513)
			r23 = (r9 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(r16, (-0.85714297878500167), 0.23000000417232513)
			r16 = (r9 > 0.0)
			r9 = (r16 and 1.0 or 0.0)
			r16 = (r12 * 0)
			r12 = (r3 + (-0.17000000178813934))
			r25 = (r3 + (-0.2800000011920929))
			r26 = (0.0 - r24)
			r24 = (r26 + r9)
			r9 = fma(r15, 2.0, 0)
			r15 = fma(r21, 2.0, 0)
			r21 = fma(r16, 2.0, 0)
			r16 = fma(0.54545457008456411, r12, 0.73000001907348633)
			r26 = fma(1.1818176030127439, r12, 0.9100000262260437)
			r27 = fma(0.54545457008456411, r12, 0.73000001907348633)
			r12 = (r3 + (-0.47999998927116394))
			r28 = fma((-0.5), r25, 0.79000002145767212)
			r29 = fma(0.33333399560713783, r25, 1.0399999618530273)
			r30 = fma((-0.5), r25, 0.79000002145767212)
			r25 = (r3 + (-0.74000000953674316))
			r31 = fma((-1.5833327331478468), r12, 0.41999998688697815)
			r32 = fma(0.052166963489433706, r12, 1.1200000047683716)
			r33 = fma((-1.5833327331478468), r12, 0.41999998688697815)
			r12 = fma(0.062307488452745891, r25, 1.1338000297546387)
			r34 = (0.0 - r22)
			r22 = (r34 + r11)
			r11 = (r3 >= 0)
			r34 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.17000000178813934)
			r35 = (r11 and 1.0 or 0.0)
			r11 = fma((-0.42307693630280624), r25, 0.10999999940395355)
			r36 = fma(r34, (-0.49000000953674316), 0.49000000953674316)
			r37 = (0.0 - r35)
			r38 = fma(r34, r37, r34)
			r37 = fma(r34, (-0.49000000953674316), 0.49000000953674316)
			r39 = fma(r34, (-0.49000000953674316), 0.49000000953674316)
			r34 = fma((-0.42307693630280624), r25, 0.10999999940395355)
			r25 = fma(r6, r38, r36)
			r6 = fma(r18, r38, r39)
			r39 = fma(r17, r38, r37)
			r38 = (r22 * 0)
			r22 = (r24 * 0)
			r24 = (r3 >= 0.2800000011920929)
			r37 = (r24 and 1.0 or 0.0)
			r24 = (r8 * 0)
			r8 = (0.0 - r37)
			r17 = fma(r35, r8, r35)
			r8 = (r3 >= 0.40000000596046448)
			r35 = (r8 and 1.0 or 0.0)
			r8 = (r1 + D[2][4])
			r18 = fma(r16, r17, r25)
			r16 = fma(r26, r17, r39)
			r26 = (0.0 - r35)
			r39 = fma(r37, r26, r37)
			r37 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r36 = fma(r27, r17, r6)
			r27 = (r21 * r24)
			r6 = fma(r28, r39, r18)
			r28 = fma(r29, r39, r16)
			r29 = fma(r30, r39, r36)
			r30 = (r9 * r38)
			r36 = (r15 * r22)
			r39 = fma(r30, (-2.0), r9)
			r9 = fma(r36, (-2.0), r15)
			r15 = (r38 * r37)
			r38 = fma(r15, (-2.0), r37)
			r15 = (r22 * r26)
			r22 = (r24 * r25)
			r24 = fma(r27, (-2.0), r21)
			r21 = fma(r15, (-2.0), r26)
			r15 = fma(r22, (-2.0), r25)
			r25 = A.LocalVecAttr[1]
			r22 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r27 = (r3 >= 0.47999998927116394)
			r37 = (r27 and 1.0 or 0.0)
			r27 = (0.0 - r37)
			r36 = fma(r35, r27, r35)
			r35 = fma(r10, r36, r6)
			r6 = fma(r19, r36, r28)
			r28 = fma(r20, r36, r29)
			r29 = (r4 + (-0.5))
			r4 = ((-0.41503749927884381) * r8)
			r36 = exp2(r4)
			r4 = fma((-3.4760594464519032), r36, 3.4760594464519032)
			r36 = (0.0 - r4)
			r4 = (r36 + r8)
			r36 = (r4 * 4)
			r4 = (r36 * 0)
			r36 = (r4 * 0)
			r20 = (r4 * (-1))
			r19 = (r4 * 0)
			r4 = ((-0.41503749927884381) * r8)
			r8 = exp2(r4)
			r4 = fma(r8, (-4), 4)
			r8 = (r3 >= 0.60000002384185791)
			r10 = (r8 and 1.0 or 0.0)
			r8 = A.ScaleAttr[4]
			r27 = fma(r29, 0, r38)
			r38 = A.LocalPosAttr[1]
			r29 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r16 = (r2 + (-0.5))
			r2 = (0.0 - r10)
			r18 = fma(r37, r2, r37)
			r2 = (r5 + (-0.5))
			r5 = fma(r4, r25, r36)
			r36 = fma(r4, r22, r20)
			r20 = fma(r16, 0, r15)
			r15 = (r3 >= 0.74000000953674316)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r31, r18, r35)
			r31 = fma(r2, 3.1415927410125732, r21)
			r21 = fma(r32, r18, r6)
			r6 = (0.0 - r16)
			r32 = fma(r10, r6, r10)
			r10 = fma(r4, r26, r19)
			r19 = fma(r33, r18, r28)
			r28 = fma(r39, r1, r27)
			r27 = fma(r24, r1, r20)
			r24 = fma(r9, r1, r31)
			r9 = fma(r7, r32, r21)
			r21 = fma(r13, r32, r15)
			r15 = fma(r23, r32, r19)
			r32 = (r3 >= 1)
			r3 = (r32 and 1.0 or 0.0)
			r32 = fma(r5, r8, r38)
			r5 = fma(r36, r8, r29)
			r29 = fma(r10, r8, r30)
			r8 = (0.0 - r3)
			r10 = fma(r16, r8, r16)
			r8 = fma(r11, r10, r21)
			r21 = fma(r12, r10, r9)
			r9 = fma(r34, r10, r15)
			r15 = fma(r3, 0, r8)
			r8 = fma(r3, 0, r9)
			r9 = (r32 * D[6][1])
			r34 = A.ScaleAttr[3]
			r10 = (r32 * D[4][1])
			r12 = cos(r27)
			r11 = fma(r3, 1.1499999761581421, r21)
			r3 = A.ScaleAttr[2]
			r21 = sin(r28)
			r16 = (r32 * D[5][1])
			r32 = cos(r28)
			r28 = cos(r24)
			r30 = sin(r24)
			r24 = fma(r5, D[6][2], r9)
			r9 = fma(r5, D[4][2], r10)
			r10 = fma(r5, D[5][2], r16)
			r5 = sin(r27)
			r27 = (r14 * r15)
			r14 = fma(r29, D[6][3], r24)
			K[11] = (r12 * r21)
			r24 = (r21 * r28)
			r15 = (r21 * r30)
			K[9] = (r12 * r32)
			r21 = (r32 * r30)
			r16 = (r32 * r28)
			K[8] = (r12 * r28)
			K[30] = (r12 * r30)
			r12 = fma(r29, D[5][3], r10)
			r10 = (r11 * r3)
			r11 = (r8 * r34)
			K[18] = (r10 * D[3][3])
			r10 = fma(r29, D[4][3], r9)
			K[19] = fma(r5, r16, r15)
			K[20] = fma(r5, r15, r16)
			K[15] = (r27 * D[3][2])
			r27 = (0.0 - r21)
			K[29] = fma(r5, r24, r27)
			r27 = (0.0 - r24)
			K[28] = fma(r5, r21, r27)
			K[14] = (r11 * D[3][4])
			K[10] = (0.0 - r5)
			K[23] = (r10 + D[4][4])
			K[21] = (r14 + D[6][4])
			K[17] = (r12 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r8 = fma(0.5, 1, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[18] * r8)
			r8 = (K[15] * r6)
			r6 = (r5 * K[10])
			r9 = (K[14] * r7)
			r7 = fma(r8, K[8], r6)
			r6 = (r5 * K[11])
			r10 = (r5 * K[9])
			r11 = fma(r8, K[19], r10)
			r10 = (0.0 * r5)
			r5 = fma(r8, K[29], r6)
			r6 = fma(0.0, r8, r10)
			r8 = fma(K[30], r9, r7)
			r7 = fma(K[28], r9, r11)
			r11 = fma(K[20], r9, r5)
			r5 = fma(0.0, r9, r6)
			r9 = (0.0 + r8)
			r8 = (r9 * K[22])
			r6 = (r9 * K[16])
			r10 = (r9 * K[12])
			r9 = (0.0 + r7)
			r7 = fma(r9, K[13], r8)
			r8 = fma(r9, K[27], r6)
			r6 = fma(r9, K[26], r10)
			r9 = (0.0 + r11)
			r11 = fma(r9, K[25], r7)
			r7 = (r5 + 1.0)
			r5 = fma(r9, K[7], r8)
			r8 = fma(r9, K[24], r6)
			r6 = fma(K[23], r7, r11)
			r11 = fma(K[21], r7, r8)
			r8 = fma(K[17], r7, r5)
			r5 = (r6 * W[0][1])
			r7 = (r6 * W[1][1])
			r9 = fma(r8, W[0][2], r5)
			r5 = (r6 * W[2][1])
			r10 = fma(r11, W[0][3], r9)
			r9 = fma(r8, W[1][2], r7)
			r7 = fma(r8, W[2][2], r5)
			r5 = (r10 + W[0][4])
			r10 = fma(r11, W[1][3], r9)
			r9 = fma(r11, W[2][3], r7)
			r7 = (r6 * W[3][1])
			r12 = (r5 * W[7][1])
			r13 = (r10 + W[1][4])
			r10 = (r9 + W[2][4])
			r9 = (r5 * W[6][1])
			r5 = fma(r8, W[3][2], r7)
			r7 = (r6 * W[8][1])
			r14 = (r6 * W[11][1])
			r15 = (r10 + 1)
			r10 = fma(r13, W[6][2], r9)
			r9 = fma(r13, W[7][2], r12)
			r12 = fma(r11, W[3][3], r5)
			r5 = fma(r8, W[8][2], r7)
			r7 = fma(r8, W[11][2], r14)
			r14 = fma(r15, W[6][3], r10)
			r10 = fma(r15, W[7][3], r9)
			r9 = (r12 + W[3][4])
			r12 = (r6 * W[9][1])
			r6 = fma(r9, W[7][4], r10)
			r10 = fma(r8, W[9][2], r12)
			r8 = (1.0 / r6)
			r6 = fma(r11, W[11][3], r7)
			r7 = fma(r9, W[6][4], r14)
			r9 = fma(r11, W[8][3], r5)
			r5 = fma(r11, W[9][3], r10)
			r11 = (r7 * r8)
			r7 = (r6 + W[11][4])
			r6 = (r9 + W[8][4])
			r9 = (r5 + W[9][4])
			r5 = (r11 * r7)
			r2 = r6
			r4 = r9
			r1 = r5
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

