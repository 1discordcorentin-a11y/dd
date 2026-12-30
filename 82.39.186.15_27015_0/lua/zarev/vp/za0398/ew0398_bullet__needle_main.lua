-- oink.industries
-- lua source: lua/zarev/vp/za0398/ew0398_bullet__needle_main.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[10] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[30] = r6
			else
				K[30] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[11] = r9
			else
				K[11] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[10] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r11)
			r10 = (r4 + r11)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r9 = floor(r10)
			r10 = (r9 < 0.0)
			r6 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r13 = (r3 + (-0.17000000178813934))
			r14 = (r9 > 0.0)
			r9 = (r14 and 1.0 or 0.0)
			r14 = fma(r10, 1.4117647471312418, 0.49000000953674316)
			r15 = fma(r10, 2.4705883074796731, 0.49000000953674316)
			r16 = fma(r10, 1.4117647471312418, 0.49000000953674316)
			r10 = (0.0 - r6)
			r6 = (r10 + r9)
			r9 = (r2 * 2.0)
			r10 = (r11 * 2.0)
			r17 = floor(r9)
			r9 = (r3 + (-0.2800000011920929))
			r18 = floor(r10)
			r10 = (r3 + (-0.40000000596046448))
			r19 = fma(0.54545457008456411, r13, 0.73000001907348633)
			r20 = fma(1.1818176030127439, r13, 0.9100000262260437)
			r21 = fma(0.54545457008456411, r13, 0.73000001907348633)
			r13 = fma((-0.5), r9, 0.79000002145767212)
			r22 = fma(0.33333399560713783, r9, 1.0399999618530273)
			r23 = fma((-0.5), r9, 0.79000002145767212)
			r9 = fma((-3.8750012107195992), r10, 0.73000001907348633)
			r24 = fma(0.49999962747089244, r10, 1.0800000429153442)
			r25 = fma((-3.8750012107195992), r10, 0.73000001907348633)
			r10 = (r3 + (-0.60000002384185791))
			r26 = (r3 + (-0.74000000953674316))
			r27 = (r17 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma((-0.85714297878500167), r10, 0.23000000417232513)
			r29 = fma(0.053857059532273786, r10, 1.1262600421905518)
			r30 = fma((-0.85714297878500167), r10, 0.23000000417232513)
			r10 = fma(r26, (-0.42307693630280624), 0.10999999940395355)
			r31 = fma(r26, 0.062307488452745891, 1.1338000297546387)
			r32 = fma(r26, (-0.42307693630280624), 0.10999999940395355)
			r26 = (r17 > 0.0)
			r17 = (r26 and 1.0 or 0.0)
			r26 = (r18 < 0.0)
			r33 = (r26 and 1.0 or 0.0)
			r26 = (r18 > 0.0)
			r18 = (r26 and 1.0 or 0.0)
			r26 = (r12 * 0)
			r12 = (r3 >= 0)
			r34 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r28)
			r28 = (r12 + r17)
			r17 = (r3 >= 0.17000000178813934)
			r12 = (r17 and 1.0 or 0.0)
			r17 = (r7 * 0)
			r7 = (0.0 - r33)
			r33 = (r7 + r18)
			r18 = (r3 + (-0.47999998927116394))
			r7 = fma(r34, (-0.49000000953674316), 0.49000000953674316)
			r35 = fma(r34, (-0.49000000953674316), 0.49000000953674316)
			r36 = fma(r34, (-0.49000000953674316), 0.49000000953674316)
			r37 = (0.0 - r12)
			r38 = fma(r34, r37, r34)
			r37 = fma(r26, 2.0, 0)
			r26 = fma(r17, 2.0, 0)
			r17 = (r3 >= 0.2800000011920929)
			r34 = (r17 and 1.0 or 0.0)
			r17 = fma(r15, r38, r35)
			r15 = A.InitRotateAttr[1]
			r35 = A.InitRotateAttr[2]
			r39 = A.InitRotateAttr[3]
			r40 = (r5 * 0)
			r5 = fma(r14, r38, r7)
			r14 = fma((-1.5833327331478468), r18, 0.41999998688697815)
			r7 = fma(0.052166963489433706, r18, 1.1200000047683716)
			r41 = (0.0 - r34)
			r42 = fma(r12, r41, r12)
			r12 = fma((-1.5833327331478468), r18, 0.41999998688697815)
			r18 = (r3 >= 0.40000000596046448)
			r41 = (r18 and 1.0 or 0.0)
			r18 = fma(r16, r38, r36)
			r16 = fma(r40, 2.0, 0)
			r40 = (r33 * 0)
			r33 = fma(r19, r42, r5)
			r5 = (0.0 - r41)
			r19 = fma(r34, r5, r34)
			r34 = fma(r21, r42, r18)
			r18 = fma(r20, r42, r17)
			r42 = (r16 * r40)
			r17 = (r6 * 0)
			r6 = fma(r13, r19, r33)
			r33 = A.ScaleAttr[4]
			r13 = (r28 * 0)
			r28 = fma(r22, r19, r18)
			r18 = fma(r23, r19, r34)
			r34 = fma(r42, (-2.0), r16)
			r42 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r19 = (r1 + D[2][4])
			r22 = (r3 >= 0.47999998927116394)
			r20 = (r22 and 1.0 or 0.0)
			r22 = (r26 * r17)
			r21 = (r40 * r35)
			r40 = (r37 * r13)
			r5 = (r13 * r15)
			r13 = (r17 * r39)
			r17 = (0.0 - r20)
			r36 = fma(r41, r17, r41)
			r41 = fma(r22, (-2.0), r26)
			r26 = fma(r21, (-2.0), r35)
			r35 = (r3 >= 0.60000002384185791)
			r21 = (r35 and 1.0 or 0.0)
			r35 = fma(r5, (-2.0), r15)
			r15 = fma(r13, (-2.0), r39)
			r39 = fma(r9, r36, r6)
			r9 = fma(r24, r36, r28)
			r24 = fma(r25, r36, r18)
			r18 = fma(r40, (-2.0), r37)
			r37 = (r3 >= 0.74000000953674316)
			r40 = (r37 and 1.0 or 0.0)
			r37 = (r4 + (-0.5))
			r4 = (0.0 - r21)
			r36 = fma(r20, r4, r20)
			r4 = ((-0.41503749927884381) * r19)
			r20 = exp2(r4)
			r4 = fma((-3.4760594464519032), r20, 3.4760594464519032)
			r20 = (0.0 - r4)
			r4 = (r20 + r19)
			r20 = (r4 * 4)
			r4 = (r20 * 0)
			r20 = (r4 * 0)
			r25 = (r4 * (-1))
			r28 = (r4 * 0)
			r4 = ((-0.41503749927884381) * r19)
			r19 = exp2(r4)
			r4 = fma(r19, (-4), 4)
			r19 = (0.0 - r40)
			r6 = fma(r21, r19, r21)
			r21 = (r11 + (-0.5))
			r11 = fma(r7, r36, r9)
			r7 = A.ScaleAttr[2]
			r9 = (r3 >= 1)
			r3 = (r9 and 1.0 or 0.0)
			r9 = fma(r14, r36, r39)
			r14 = fma(r37, 0, r35)
			r37 = A.LocalPosAttr[1]
			r35 = A.LocalPosAttr[2]
			r39 = A.LocalPosAttr[3]
			r19 = fma(r21, 0, r15)
			r15 = fma(r29, r6, r11)
			r29 = (0.0 - r3)
			r11 = fma(r40, r29, r40)
			r40 = (r2 + (-0.5))
			r2 = fma(r27, r6, r9)
			r27 = fma(r18, r1, r14)
			r18 = A.ScaleAttr[3]
			r14 = fma(r12, r36, r24)
			r36 = fma(r41, r1, r19)
			r41 = fma(r31, r11, r15)
			r15 = fma(r40, 3.1415927410125732, r26)
			r40 = fma(r10, r11, r2)
			r2 = fma(r4, r42, r20)
			r20 = fma(r30, r6, r14)
			r14 = fma(r3, 1.1499999761581421, r41)
			r41 = fma(r34, r1, r15)
			r15 = fma(r3, 0, r40)
			r40 = fma(r32, r11, r20)
			r20 = cos(r27)
			r11 = (r14 * r7)
			r14 = sin(r27)
			r27 = fma(r4, r23, r28)
			r28 = cos(r36)
			r23 = (r8 * r15)
			r15 = sin(r41)
			r8 = fma(r2, r33, r37)
			r2 = cos(r41)
			r41 = fma(r3, 0, r40)
			r40 = sin(r36)
			K[24] = (r11 * D[3][3])
			r11 = fma(r4, r16, r25)
			K[8] = (r23 * D[3][2])
			r23 = (r41 * r18)
			r18 = fma(r11, r33, r35)
			r35 = fma(r27, r33, r39)
			K[12] = (r28 * r20)
			r27 = (r15 * r20)
			r39 = (r2 * r20)
			r20 = (r14 * r15)
			K[13] = (r28 * r15)
			K[15] = (r23 * D[3][4])
			K[14] = (r28 * r2)
			K[16] = (0.0 - r40)
			K[17] = (r28 * r14)
			r28 = (r14 * r2)
			K[19] = fma(r40, r39, r20)
			K[28] = fma(r40, r20, r39)
			r20 = (0.0 - r27)
			K[25] = fma(r40, r28, r20)
			r20 = (0.0 - r28)
			K[26] = fma(r40, r27, r20)
			r40 = (r8 * D[4][1])
			r20 = (r8 * D[6][1])
			r27 = (r8 * D[5][1])
			r8 = fma(r18, D[4][2], r40)
			r40 = fma(r18, D[6][2], r20)
			r20 = fma(r18, D[5][2], r27)
			r27 = fma(r35, D[4][3], r8)
			r8 = fma(r35, D[5][3], r20)
			K[22] = (r27 + D[4][4])
			r27 = fma(r35, D[6][3], r40)
			K[21] = (r8 + D[5][4])
			K[18] = (r27 + D[6][4])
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
			r8 = fma(0.5, 1, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[24] * r8)
			r8 = (K[8] * r6)
			r6 = (r5 * K[16])
			r9 = (r5 * K[12])
			r10 = (K[15] * r7)
			r7 = fma(r8, K[14], r6)
			r6 = (r5 * K[17])
			r11 = (0.0 * r5)
			r5 = fma(r8, K[19], r9)
			r9 = fma(K[13], r10, r7)
			r7 = fma(r8, K[25], r6)
			r6 = fma(0.0, r8, r11)
			r11 = fma(K[26], r10, r5)
			r5 = (0.0 + r9)
			r9 = fma(K[28], r10, r7)
			r7 = (0.0 + r11)
			r11 = (r5 * K[29])
			r8 = fma(0.0, r10, r6)
			r10 = (0.0 + r9)
			r9 = (r5 * K[30])
			r6 = fma(r7, K[23], r11)
			r11 = (r5 * K[27])
			r5 = (r8 + 1.0)
			r8 = fma(r7, K[7], r9)
			r9 = fma(r10, K[20], r6)
			r6 = fma(r7, K[10], r11)
			r11 = fma(r10, K[11], r8)
			r8 = fma(K[22], r5, r9)
			r9 = fma(r10, K[9], r6)
			r6 = fma(K[21], r5, r11)
			r11 = (r8 * W[0][1])
			r10 = fma(K[18], r5, r9)
			r5 = (r8 * W[1][1])
			r9 = fma(r6, W[0][2], r11)
			r11 = (r8 * W[2][1])
			r7 = fma(r6, W[1][2], r5)
			r5 = fma(r10, W[0][3], r9)
			r9 = fma(r6, W[2][2], r11)
			r11 = fma(r10, W[1][3], r7)
			r7 = (r5 + W[0][4])
			r5 = fma(r10, W[2][3], r9)
			r9 = (r11 + W[1][4])
			r11 = (r7 * W[7][1])
			r12 = (r8 * W[3][1])
			r13 = (r7 * W[6][1])
			r7 = (r5 + W[2][4])
			r5 = fma(r9, W[7][2], r11)
			r11 = fma(r6, W[3][2], r12)
			r12 = fma(r9, W[6][2], r13)
			r13 = (r7 + 0)
			r7 = fma(r10, W[3][3], r11)
			r11 = (r8 * W[11][1])
			r9 = fma(r13, W[7][3], r5)
			r5 = fma(r13, W[6][3], r12)
			r12 = (r8 * W[9][1])
			r13 = (r7 + W[3][4])
			r7 = (r8 * W[8][1])
			r8 = fma(r6, W[9][2], r12)
			r12 = fma(r13, W[7][4], r9)
			r9 = (1.0 / r12)
			r12 = fma(r6, W[11][2], r11)
			r11 = fma(r6, W[8][2], r7)
			r7 = fma(r13, W[6][4], r5)
			r13 = fma(r10, W[9][3], r8)
			r8 = fma(r10, W[11][3], r12)
			r12 = fma(r10, W[8][3], r11)
			r11 = (r7 * r9)
			r9 = (r8 + W[11][4])
			r3 = r9
			r8 = (r13 + W[9][4])
			r13 = (r12 + W[8][4])
			r12 = (r11 * r9)
			r2 = r13
			r4 = r8
			r1 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

