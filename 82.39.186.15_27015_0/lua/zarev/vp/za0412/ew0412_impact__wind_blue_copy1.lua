-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_impact__wind_blue_copy1.lua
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[10][2], D[10][2], r2)
			r2 = A.RandomAttr[1]
			r8 = sqrt(r5)
			r9 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r9)
			r10 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r10)
			r11 = (r8 > 0.0)
			r12 = (r7 > 0.0)
			r7 = (r6 > 0.0)
			r6 = r8
			if r11 then
				r8 = rsq(r5)
				r5 = r8
			else
				r5 = 0
			end
			r8 = mn(0.0, r2)
			r13 = r5
			if r12 then
				r5 = rsq(r9)
				r9 = r5
			else
				r9 = 0
			end
			r5 = r9
			if (not r11) then
				r13 = 0
			end
			K[17] = r13
			if r7 then
				r14 = rsq(r10)
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r8 + (-0.0))
			r8 = clamp(r14, 0.0, 1.0)
			r14 = r10
			if r11 then
				r15 = (r13 * D[8][1])
				r6 = r15
			end
			K[30] = r6
			if r11 then
				r6 = (r13 * D[9][1])
				K[24] = r6
			else
				K[24] = 0
			end
			if r12 then
				r6 = (r9 * D[8][2])
				r15 = r6
			else
				r15 = 0
			end
			K[23] = r15
			if r12 then
				r15 = (r9 * D[9][2])
				r6 = r15
			else
				r6 = 0
			end
			K[10] = r6
			if r11 then
				r6 = (r13 * D[10][1])
				K[17] = r6
			end
			r6 = (r8 + r4)
			if r12 then
				r8 = (r9 * D[10][2])
				r5 = r8
			end
			K[26] = r5
			if (not r11) then
				K[30] = 0
			end
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r12) then
				K[23] = 0
			end
			if r7 then
				r12 = (r10 * D[8][3])
				r11 = r12
			else
				r11 = 0
			end
			K[27] = r11
			if r7 then
				r11 = (r10 * D[9][3])
				r12 = r11
			else
				r12 = 0
			end
			K[12] = r12
			if r7 then
				r12 = (r10 * D[10][3])
				r14 = r12
			end
			K[14] = r14
			if (not r7) then
				K[14] = 0
			end
			if (not r7) then
				K[12] = 0
			end
			if (not r7) then
				K[27] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = A.RandomAttr[2]
			r14 = (r2 * 2.0)
			r12 = floor(r14)
			r14 = (r12 < 0.0)
			r10 = (r14 and 1.0 or 0.0)
			r14 = (r7 * 2.0)
			r11 = (r12 > 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = floor(r14)
			r14 = (r3 + (-0.079999998211860657))
			r5 = A.RandomAttr[3]
			r8 = (0.0 - r10)
			r10 = (r8 + r12)
			r12 = (r3 + (-0.18000000715255737))
			r8 = (r3 + 0)
			r9 = fma(7.4999993294478067, r14, 2.2200000286102295)
			r4 = fma(5.7185990465939893, r14, 0.71814000606536865)
			r13 = fma(7.4999993294478067, r14, 2.2200000286102295)
			r14 = fma(5.5454543730443913, r12, 2.9700000286102295)
			r15 = fma(3.2990915438065751, r12, 1.2899999618530273)
			r16 = fma(5.5454543730443913, r12, 2.9700000286102295)
			r12 = (r3 + (-0.28999999165534973))
			r17 = (r11 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r11 > 0.0)
			r11 = (r17 and 1.0 or 0.0)
			r17 = (r3 + (-0.5899999737739563))
			r19 = fma(r8, 15.250000698491947, 1)
			r20 = fma(r8, 8.9767502764631129, 0)
			r21 = fma(r8, 15.250000698491947, 1)
			r8 = (r3 + (-0.41999998688697815))
			r22 = fma(4.307692025540133, r12, 3.5799999237060547)
			r23 = fma(2.9776922731286661, r12, 1.6528999805450439)
			r24 = fma(4.307692025540133, r12, 3.5799999237060547)
			r12 = fma(r17, 1.7073176617709935, 4.6399998664855957)
			r25 = fma(r17, (-0.55739032855095738), 1.9685300588607788)
			r26 = fma(2.9411766974571432, r8, 4.1399998664855957)
			r27 = fma((-0.42041122650064788), r8, 2.0399999618530273)
			r28 = fma(2.9411766974571432, r8, 4.1399998664855957)
			r8 = fma(r17, 1.7073176617709935, 4.6399998664855957)
			r17 = (0.0 - r18)
			r18 = (r17 + r11)
			r11 = (r3 >= 0)
			r17 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.079999998211860657)
			r29 = (r11 and 1.0 or 0.0)
			r11 = (r7 + r5)
			r30 = (r5 * 2.0)
			r31 = floor(r30)
			r30 = fma(r17, (-1), 1)
			r32 = (0.0 - r29)
			r33 = fma(r17, r32, r17)
			r32 = (r2 + r7)
			r34 = fma(r17, 0, 0)
			r35 = (r2 + r5)
			r36 = fma(r19, r33, r30)
			r30 = fma(r32, 0.5, (-0.5))
			r32 = fma(r11, 0.5, (-0.5))
			r11 = fma(r17, (-1), 1)
			r17 = fma(r35, 0.5, (-0.5))
			r35 = (r30 * 0)
			r30 = (r32 * 0)
			r32 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = (r31 < 0.0)
			r39 = (r38 and 1.0 or 0.0)
			r38 = fma(r20, r33, r34)
			r34 = (r31 > 0.0)
			r31 = (r34 and 1.0 or 0.0)
			r34 = (r17 * 0)
			r17 = (r3 >= 0.18000000715255737)
			r20 = (r17 and 1.0 or 0.0)
			r17 = fma(r21, r33, r11)
			r33 = fma(r35, 2.0, 0)
			r35 = (0.0 - r39)
			r39 = (r35 + r31)
			r31 = (r18 * 0)
			r18 = (r3 >= 0.28999999165534973)
			r35 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r20)
			r21 = fma(r29, r18, r29)
			r29 = fma(r30, 2.0, 0)
			r30 = fma(r34, 2.0, 0)
			r34 = (r39 * 0)
			r39 = (r10 * 0)
			r10 = (0.0 - r35)
			r18 = fma(r20, r10, r20)
			r10 = fma(r4, r21, r38)
			r4 = fma(r13, r21, r17)
			r13 = (r33 * r31)
			r17 = fma(r9, r21, r36)
			r21 = (r29 * r34)
			r36 = (r31 * r32)
			r31 = fma(r15, r18, r10)
			r15 = (r3 >= 0.41999998688697815)
			r10 = (r15 and 1.0 or 0.0)
			r15 = fma(r13, (-2.0), r33)
			r13 = (r30 * r39)
			r33 = (r34 * r19)
			r34 = (r39 * r37)
			r39 = fma(r36, (-2.0), r32)
			r32 = fma(r14, r18, r17)
			r14 = A.ScaleAttr[2]
			r17 = (0.0 - r10)
			r36 = fma(r35, r17, r35)
			r17 = (r3 >= 0.5899999737739563)
			r35 = (r17 and 1.0 or 0.0)
			r17 = fma(r21, (-2.0), r29)
			r21 = fma(r33, (-2.0), r19)
			r19 = fma(r13, (-2.0), r30)
			r13 = A.ScaleAttr[3]
			r30 = fma(r34, (-2.0), r37)
			r37 = (r5 + (-0.5))
			r5 = fma(r22, r36, r32)
			r32 = fma(r23, r36, r31)
			r31 = (0.0 - r35)
			r23 = fma(r10, r31, r10)
			r31 = (r7 + (-0.5))
			r7 = (r3 >= 1)
			r3 = (r7 and 1.0 or 0.0)
			r7 = fma(r16, r18, r4)
			r16 = fma(r37, 6.2831854820251465, r30)
			r37 = (r2 + (-0.5))
			r2 = fma(r27, r23, r32)
			r27 = fma(r31, 0, r21)
			r31 = fma(r26, r23, r5)
			r5 = (0.0 - r3)
			r26 = fma(r35, r5, r35)
			r5 = fma(r24, r36, r7)
			r36 = fma(r37, 1.0471975803375244, r39)
			r39 = fma(r19, r1, r16)
			r19 = fma(r25, r26, r2)
			r25 = fma(r28, r23, r5)
			r23 = fma(r15, r1, r36)
			r36 = fma(r12, r26, r31)
			r12 = fma(r17, r1, r27)
			r17 = fma(r3, 1.7400000095367432, r19)
			r19 = fma(r8, r26, r25)
			r8 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			r27 = fma(r3, 5.3400001525878906, r36)
			r36 = cos(r23)
			r31 = (r17 * r14)
			r14 = sin(r23)
			r23 = fma(r3, 5.3400001525878906, r19)
			r3 = cos(r39)
			r19 = (r1 + D[2][4])
			r1 = sin(r39)
			r39 = A.ScaleAttr[4]
			r17 = sin(r12)
			K[16] = (r31 * D[3][3])
			r31 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			r28 = (r6 * r27)
			r6 = cos(r12)
			r12 = (r23 * r13)
			r13 = (r14 * r3)
			r23 = (r36 * r1)
			r27 = (r1 * r14)
			r2 = (r36 * r3)
			K[28] = (r28 * D[3][2])
			r28 = (0.0 - r23)
			K[15] = fma(r17, r13, r28)
			r28 = ((-0.15200313166341733) * r19)
			r16 = exp2(r28)
			r28 = fma((-9.4912190572137671), r16, 9.4912190572137671)
			r16 = (0.0 - r28)
			r28 = (r16 + r19)
			r16 = (r28 * 9.9999976158147774)
			r28 = (r16 * 0)
			r16 = (r28 * 0)
			r37 = (r28 * (-1))
			r24 = (r28 * 0)
			r28 = ((-0.15200313166341733) * r19)
			r19 = exp2(r28)
			r28 = fma(r19, (-9.9999976158147774), 9.9999976158147774)
			K[29] = (r12 * D[3][4])
			K[18] = (r6 * r3)
			K[19] = fma(r17, r27, r2)
			r3 = fma(r28, r8, r16)
			r16 = fma(r28, r26, r37)
			K[20] = fma(r17, r2, r27)
			K[21] = (r6 * r1)
			r1 = fma(r28, r25, r24)
			K[25] = (r6 * r14)
			r14 = (0.0 - r13)
			K[7] = fma(r17, r23, r14)
			r14 = fma(r16, r39, r15)
			r16 = fma(r3, r39, r31)
			r3 = fma(r1, r39, r5)
			K[11] = (r6 * r36)
			K[13] = (0.0 - r17)
			r17 = (r16 * D[4][1])
			r6 = (r16 * D[6][1])
			r36 = (r16 * D[5][1])
			r16 = fma(r14, D[4][2], r17)
			r17 = fma(r14, D[5][2], r36)
			r36 = fma(r3, D[4][3], r16)
			r16 = fma(r14, D[6][2], r6)
			r14 = fma(r3, D[5][3], r17)
			K[22] = (r36 + D[4][4])
			r36 = fma(r3, D[6][3], r16)
			K[8] = (r14 + D[5][4])
			K[9] = (r36 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0.30000001192092896, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r8)
			r8 = (K[28] * r6)
			r6 = (r5 * K[15])
			r9 = (K[29] * r7)
			r7 = (r5 * K[19])
			r10 = fma(r8, K[18], r6)
			r6 = fma(r8, K[21], r7)
			r7 = fma(K[20], r9, r10)
			r10 = (r5 * K[25])
			r11 = fma(K[7], r9, r6)
			r6 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[13], r10)
			r10 = (0.0 + r11)
			r11 = (r6 * K[30])
			r12 = fma(0.0, r8, r7)
			r8 = fma(K[11], r9, r5)
			r5 = fma(r10, K[23], r11)
			r11 = (r6 * K[24])
			r7 = fma(0.0, r9, r12)
			r12 = (0.0 + r8)
			r8 = (r6 * K[17])
			r6 = fma(r10, K[10], r11)
			r11 = fma(r12, K[27], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r10, K[26], r8)
			r10 = fma(r12, K[12], r6)
			r6 = fma(K[22], r5, r11)
			r11 = fma(r12, K[14], r7)
			r12 = fma(K[8], r5, r10)
			r10 = (r6 * W[0][1])
			r7 = (r6 * W[1][1])
			r8 = fma(K[9], r5, r11)
			r5 = (r6 * W[2][1])
			r11 = (r6 * W[9][1])
			r9 = (r6 * W[8][1])
			r13 = fma(r12, W[0][2], r10)
			r10 = fma(r12, W[1][2], r7)
			r7 = (r6 * W[3][1])
			r14 = fma(r12, W[2][2], r5)
			r5 = fma(r12, W[9][2], r11)
			r11 = fma(r12, W[8][2], r9)
			r9 = fma(r8, W[0][3], r13)
			r13 = fma(r8, W[1][3], r10)
			r10 = fma(r12, W[3][2], r7)
			r7 = fma(r8, W[2][3], r14)
			r14 = fma(r8, W[9][3], r5)
			r5 = fma(r8, W[8][3], r11)
			r11 = (r9 + W[0][4])
			r9 = (r13 + W[1][4])
			r13 = fma(r8, W[3][3], r10)
			r10 = (r7 + W[2][4])
			r7 = (r14 + W[9][4])
			r14 = (r5 + W[8][4])
			r5 = (r11 * W[7][1])
			r15 = (r11 * W[6][1])
			r11 = (r13 + W[3][4])
			r13 = (r10 + 0.05000000074505806)
			r10 = fma(r9, W[7][2], r5)
			r5 = fma(r9, W[6][2], r15)
			r9 = (r6 * W[11][1])
			r6 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r5)
			r5 = fma(r12, W[11][2], r9)
			r9 = fma(r11, W[7][4], r6)
			r6 = fma(r11, W[6][4], r10)
			r10 = (1.0 / r9)
			r9 = fma(r8, W[11][3], r5)
			r5 = (r9 + W[11][4])
			r9 = (r6 * r10)
			r6 = (r9 * r5)
			r3 = r14
			r4 = r7
			r1 = r6
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

