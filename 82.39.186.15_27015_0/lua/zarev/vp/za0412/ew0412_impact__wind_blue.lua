-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_impact__wind_blue.lua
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
			r9 = (r6 > 0.0)
			r6 = sqrt(r8)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = mn(0.0, r4)
			r12 = D[10][3]
			if r9 then
				r13 = rsq(r7)
				r7 = r13
			else
				r7 = 0
			end
			r13 = (r6 > 0.0)
			r6 = r7
			if r10 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if (not r9) then
				r6 = 0
			end
			K[17] = r6
			r5 = (r11 + (-0.0))
			r11 = clamp(r5, 0.0, 1.0)
			if (not r9) then
				r12 = 0
			end
			K[30] = r12
			if (not r10) then
				r7 = 0
			end
			K[24] = r7
			if r13 then
				r12 = rsq(r8)
				r8 = r12
			else
				r8 = 0
			end
			r12 = r8
			if r9 then
				r8 = (r6 * D[8][1])
				K[30] = r8
			end
			if r9 then
				r8 = (r6 * D[9][1])
				K[16] = r8
			else
				K[16] = 0
			end
			if r10 then
				r8 = (r7 * D[8][2])
				r5 = r8
			else
				r5 = 0
			end
			K[9] = r5
			if r10 then
				r5 = (r7 * D[9][2])
				r8 = r5
			else
				r8 = 0
			end
			r5 = (r11 + r2)
			K[18] = r8
			if r9 then
				r9 = (r6 * D[10][1])
				K[17] = r9
			end
			if r10 then
				r9 = (r7 * D[10][2])
				K[24] = r9
			end
			if (not r10) then
				K[18] = 0
			end
			if (not r10) then
				K[9] = 0
			end
			if (not r13) then
				r12 = 0
			end
			K[21] = r12
			if r13 then
				r10 = (r12 * D[8][3])
				K[12] = r10
			else
				K[12] = 0
			end
			if r13 then
				r10 = (r12 * D[9][3])
				K[7] = r10
			else
				K[7] = 0
			end
			if r13 then
				r13 = (r12 * D[10][3])
				K[21] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r12 = (r4 * 2.0)
			r10 = floor(r12)
			r12 = A.RandomAttr[3]
			r9 = (r10 > 0.0)
			r7 = (r9 and 1.0 or 0.0)
			r9 = (r10 < 0.0)
			r10 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r10)
			r10 = (r7 + r9)
			r7 = (r13 * 2.0)
			r9 = floor(r7)
			r7 = (r3 + (-0.079999998211860657))
			r6 = (r12 * 2.0)
			r8 = floor(r6)
			r6 = (r3 + 0)
			r11 = fma(7.4999993294478067, r7, 2.2200000286102295)
			r2 = fma(5.7185990465939893, r7, 0.71814000606536865)
			r14 = fma(7.4999993294478067, r7, 2.2200000286102295)
			r7 = (r3 + (-0.18000000715255737))
			r15 = (r9 > 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.41999998688697815))
			r17 = (r9 < 0.0)
			r9 = (r17 and 1.0 or 0.0)
			r17 = fma(r6, 15.250000698491947, 1)
			r18 = fma(r6, 8.9767502764631129, 0)
			r19 = fma(r6, 15.250000698491947, 1)
			r6 = (r3 + (-0.5899999737739563))
			r20 = (r3 + (-0.28999999165534973))
			r21 = fma(r15, 2.9411766974571432, 4.1399998664855957)
			r22 = fma(r15, (-0.42041122650064788), 2.0399999618530273)
			r23 = fma(r15, 2.9411766974571432, 4.1399998664855957)
			r15 = fma(5.5454543730443913, r7, 2.9700000286102295)
			r24 = fma(3.2990915438065751, r7, 1.2899999618530273)
			r25 = fma(5.5454543730443913, r7, 2.9700000286102295)
			r7 = fma(r6, 1.7073176617709935, 4.6399998664855957)
			r26 = (r8 > 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(4.307692025540133, r20, 3.5799999237060547)
			r28 = fma(2.9776922731286661, r20, 1.6528999805450439)
			r29 = fma(4.307692025540133, r20, 3.5799999237060547)
			r20 = fma(r6, (-0.55739032855095738), 1.9685300588607788)
			r30 = (0.0 - r9)
			r9 = (r16 + r30)
			r16 = (r8 < 0.0)
			r8 = (r16 and 1.0 or 0.0)
			r16 = (r3 >= 0)
			r30 = (r16 and 1.0 or 0.0)
			r16 = (r13 + r12)
			r31 = (r3 >= 0.079999998211860657)
			r32 = (r31 and 1.0 or 0.0)
			r31 = (0.0 - r8)
			r8 = (r27 + r31)
			r27 = fma(r30, (-1), 1)
			r31 = (r4 + r13)
			r33 = (0.0 - r32)
			r34 = fma(r30, r33, r30)
			r33 = (r4 + r12)
			r35 = fma(r31, 0.5, (-0.5))
			r31 = fma(r17, r34, r27)
			r27 = fma(r16, 0.5, (-0.5))
			r16 = fma(r30, 0, 0)
			r17 = fma(r30, (-1), 1)
			r30 = fma(r33, 0.5, (-0.5))
			r33 = (r35 * 0)
			r35 = (r27 * 0)
			r27 = A.InitRotateAttr[1]
			r36 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = fma(r6, 1.7073176617709935, 4.6399998664855957)
			r6 = (r3 >= 0.18000000715255737)
			r39 = (r6 and 1.0 or 0.0)
			r6 = (r30 * 0)
			r30 = (r3 >= 0.28999999165534973)
			r40 = (r30 and 1.0 or 0.0)
			r30 = fma(r18, r34, r16)
			r18 = fma(r33, 2.0, 0)
			r33 = (r9 * 0)
			r9 = (0.0 - r39)
			r16 = fma(r32, r9, r32)
			r32 = fma(r6, 2.0, 0)
			r6 = (0.0 - r40)
			r9 = fma(r39, r6, r39)
			r39 = (r10 * 0)
			r10 = (r18 * r33)
			r6 = fma(r2, r16, r30)
			r2 = fma(r19, r34, r17)
			r34 = fma(r35, 2.0, 0)
			r35 = fma(r11, r16, r31)
			r11 = (r8 * 0)
			r8 = (r13 + (-0.5))
			r13 = fma(r24, r9, r6)
			r24 = fma(r10, (-2.0), r18)
			r10 = (r32 * r39)
			r18 = fma(r14, r16, r2)
			r2 = (r33 * r27)
			r33 = fma(r15, r9, r35)
			r35 = (r3 >= 0.41999998688697815)
			r15 = (r35 and 1.0 or 0.0)
			r35 = (r34 * r11)
			r14 = (r11 * r36)
			r11 = (r39 * r37)
			r39 = fma(r10, (-2.0), r32)
			r10 = fma(r2, (-2.0), r27)
			r2 = fma(r25, r9, r18)
			r25 = (0.0 - r15)
			r18 = fma(r40, r25, r40)
			r25 = (r3 >= 0.5899999737739563)
			r40 = (r25 and 1.0 or 0.0)
			r25 = fma(r14, (-2.0), r36)
			r36 = fma(r11, (-2.0), r37)
			r11 = (r4 + (-0.5))
			r4 = (r3 >= 1)
			r3 = (r4 and 1.0 or 0.0)
			r4 = fma(r26, r18, r33)
			r33 = fma(r28, r18, r13)
			r28 = A.ScaleAttr[2]
			r13 = (0.0 - r40)
			r26 = fma(r15, r13, r15)
			r13 = fma(r29, r18, r2)
			r2 = A.ScaleAttr[3]
			r18 = fma(r11, 1.0471975803375244, r10)
			r11 = (r12 + (-0.5))
			r12 = fma(r21, r26, r4)
			r4 = fma(r23, r26, r13)
			r13 = fma(r35, (-2.0), r34)
			r35 = fma(r8, 0, r25)
			r8 = fma(r22, r26, r33)
			r26 = (0.0 - r3)
			r22 = fma(r40, r26, r40)
			r26 = fma(r11, 6.2831854820251465, r36)
			r36 = fma(r24, r1, r18)
			r24 = A.ScaleAttr[4]
			r18 = fma(r13, r1, r35)
			r35 = fma(r22, r20, r8)
			r8 = fma(r39, r1, r26)
			r26 = fma(r22, r7, r12)
			r7 = fma(r22, r38, r4)
			r4 = fma(r3, 1.7400000095367432, r35)
			r35 = A.LocalVecAttr[1]
			r38 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r12 = fma(r3, 5.3400001525878906, r26)
			r26 = cos(r36)
			r39 = sin(r36)
			r36 = fma(r3, 5.3400001525878906, r7)
			r7 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r13 = (r4 * r28)
			r28 = cos(r8)
			r4 = (r1 + D[2][4])
			r1 = sin(r8)
			r8 = sin(r18)
			r11 = (r5 * r12)
			r5 = cos(r18)
			K[22] = (r13 * D[3][3])
			r13 = (r36 * r2)
			K[20] = (r11 * D[3][2])
			r11 = (r39 * r28)
			r2 = (r1 * r26)
			r36 = (r39 * r1)
			r18 = (r28 * r26)
			r12 = (0.0 - r2)
			K[13] = fma(r8, r11, r12)
			r12 = (r4 * (-0.15200313166341733))
			r40 = exp2(r12)
			r12 = fma(r40, (-9.4912190572137671), 9.4912190572137671)
			r40 = (0.0 - r12)
			r12 = (r4 + r40)
			r40 = (r12 * 9.9999976158147774)
			r12 = (r40 * 0)
			r40 = (r12 * 0)
			r33 = (r12 * (-1))
			r25 = (r12 * 0)
			r12 = (r4 * (-0.15200313166341733))
			r4 = exp2(r12)
			r12 = fma(r4, (-9.9999976158147774), 9.9999976158147774)
			K[29] = (r13 * D[3][4])
			K[14] = fma(r8, r36, r18)
			K[19] = (r28 * r5)
			K[26] = fma(r8, r18, r36)
			K[23] = (r1 * r5)
			r1 = fma(r12, r35, r40)
			K[27] = (r39 * r5)
			r39 = (0.0 - r11)
			K[25] = fma(r8, r2, r39)
			r2 = fma(r12, r38, r33)
			r38 = fma(r1, r24, r7)
			r1 = fma(r12, r22, r25)
			r22 = fma(r2, r24, r3)
			K[10] = (r26 * r5)
			K[11] = (0.0 - r8)
			r8 = (r38 * D[4][1])
			r5 = fma(r1, r24, r20)
			r24 = (r38 * D[6][1])
			r20 = (r38 * D[5][1])
			r38 = fma(r22, D[4][2], r8)
			r8 = fma(r22, D[5][2], r20)
			r20 = fma(r5, D[4][3], r38)
			r38 = fma(r22, D[6][2], r24)
			r24 = fma(r5, D[5][3], r8)
			K[28] = (r20 + D[4][4])
			r20 = fma(r5, D[6][3], r38)
			K[8] = (r24 + D[5][4])
			K[15] = (r20 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.30000001192092896, r6)
			r6 = (K[22] * r5)
			r5 = (K[20] * r8)
			r8 = (r6 * K[13])
			r9 = (K[29] * r7)
			r7 = (r6 * K[14])
			r10 = fma(r5, K[19], r8)
			r8 = fma(r5, K[23], r7)
			r7 = fma(K[26], r9, r10)
			r10 = (r6 * K[27])
			r11 = fma(K[25], r9, r8)
			r8 = (0.0 + r7)
			r7 = (0.0 * r6)
			r6 = fma(r5, K[11], r10)
			r10 = (0.0 + r11)
			r11 = (r8 * K[30])
			r12 = fma(0.0, r5, r7)
			r7 = fma(K[10], r9, r6)
			r6 = (r8 * K[16])
			r5 = fma(r10, K[9], r11)
			r11 = fma(0.0, r9, r12)
			r12 = (0.0 + r7)
			r7 = (r8 * K[17])
			r8 = fma(r10, K[18], r6)
			r6 = fma(r12, K[12], r5)
			r5 = (r11 + 1.0)
			r11 = fma(r10, K[24], r7)
			r10 = fma(r12, K[7], r8)
			r8 = fma(K[28], r5, r6)
			r6 = fma(r12, K[21], r11)
			r12 = fma(K[8], r5, r10)
			r10 = (r8 * W[0][1])
			r11 = (r8 * W[1][1])
			r7 = fma(K[15], r5, r6)
			r5 = (r8 * W[2][1])
			r6 = (r8 * W[9][1])
			r9 = fma(r12, W[0][2], r10)
			r10 = fma(r12, W[1][2], r11)
			r11 = fma(r12, W[2][2], r5)
			r5 = (r8 * W[3][1])
			r13 = fma(r12, W[9][2], r6)
			r6 = fma(r7, W[0][3], r9)
			r9 = fma(r7, W[1][3], r10)
			r10 = fma(r7, W[2][3], r11)
			r11 = fma(r12, W[3][2], r5)
			r5 = fma(r7, W[9][3], r13)
			r13 = (r6 + W[0][4])
			r6 = (r9 + W[1][4])
			r9 = (r10 + W[2][4])
			r10 = fma(r7, W[3][3], r11)
			r11 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r9 + 0.05000000074505806)
			r9 = (r10 + W[3][4])
			r10 = fma(r6, W[7][2], r11)
			r11 = fma(r6, W[6][2], r14)
			r6 = (r8 * W[11][1])
			r14 = (r8 * W[8][1])
			r8 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r11)
			r11 = fma(r12, W[11][2], r6)
			r6 = fma(r12, W[8][2], r14)
			r12 = (r5 + W[9][4])
			r5 = fma(r9, W[7][4], r8)
			r8 = fma(r9, W[6][4], r10)
			r9 = (1.0 / r5)
			r5 = fma(r7, W[11][3], r11)
			r11 = fma(r7, W[8][3], r6)
			r6 = (r5 + W[11][4])
			r5 = (r11 + W[8][4])
			r11 = (r8 * r9)
			r8 = (r6 * r11)
			r3 = r5
			r4 = r12
			r1 = r8
			r2 = r6
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

