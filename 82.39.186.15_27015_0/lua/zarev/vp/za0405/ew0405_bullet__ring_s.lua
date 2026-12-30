-- oink.industries
-- lua source: lua/zarev/vp/za0405/ew0405_bullet__ring_s.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r7 > 0.0)
			r7 = (r5 > 0.0)
			if r10 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = mn(0.0, r4)
			r12 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r12 = 0
			end
			K[25] = r12
			if r7 then
				r13 = rsq(r9)
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r5 + (-0.0))
			r5 = clamp(r13, 0.0, 1.0)
			r13 = r9
			if r10 then
				r14 = (r12 * D[8][1])
				r15 = r14
			else
				r15 = 0
			end
			K[28] = r15
			if r10 then
				r15 = (r12 * D[9][1])
				K[30] = r15
			else
				K[30] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r14 = r15
			else
				r14 = 0
			end
			K[23] = r14
			if r11 then
				r14 = (r8 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			K[9] = r15
			if r10 then
				r15 = (r12 * D[10][1])
				K[25] = r15
			end
			r15 = (r5 + r6)
			if r11 then
				r5 = (r8 * D[10][2])
				r2 = r5
			end
			K[26] = r2
			if (not r10) then
				K[28] = 0
			end
			if (not r11) then
				K[26] = 0
			end
			if (not r11) then
				K[9] = 0
			end
			if (not r11) then
				K[23] = 0
			end
			if r7 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[20] = r10
			if r7 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[17] = r11
			if r7 then
				r11 = (r9 * D[10][3])
				r13 = r11
			end
			K[12] = r13
			if (not r7) then
				K[12] = 0
			end
			if (not r7) then
				K[17] = 0
			end
			if (not r7) then
				K[20] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = A.RandomAttr[2]
			r13 = (r4 * 2.0)
			r11 = floor(r13)
			r13 = A.RandomAttr[3]
			r9 = (r11 < 0.0)
			r10 = (r9 and 1.0 or 0.0)
			r9 = (r11 > 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r10)
			r10 = (r9 + r11)
			r11 = (r7 * 2.0)
			r9 = (r3 + (-0.15000000596046448))
			r2 = floor(r11)
			r11 = (r13 * 2.0)
			r5 = (r3 + (-0.28999999165534973))
			r8 = floor(r11)
			r11 = fma(3.2142861704437564, r9, 0.27000001072883606)
			r6 = fma(3.2142861704437564, r9, 0.27000001072883606)
			r12 = fma((-0.71428595757000346), r9, 1.0700000524520874)
			r9 = (r3 + (-0.85000002384185791))
			r14 = (r3 + 0)
			r16 = fma(1.7647054286152055, r5, 0.72000002861022949)
			r17 = fma(1.7647054286152055, r5, 0.72000002861022949)
			r18 = fma((-1.0588234675384371), r5, 0.97000002861022949)
			r5 = fma(r9, 0, 1.2000000476837158)
			r19 = (r2 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(r9, 0, 1.2000000476837158)
			r21 = fma(r9, (-1.533333604865647), 0.23000000417232513)
			r9 = (r3 >= 0)
			r22 = (r9 and 1.0 or 0.0)
			r9 = (r3 + (-0.46000000834465027))
			r23 = (r2 > 0.0)
			r2 = (r23 and 1.0 or 0.0)
			r23 = fma(1.2, r14, 0.090000003576278687)
			r24 = (r3 >= 0.15000000596046448)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(1.2, r14, 0.090000003576278687)
			r26 = fma((-0.46666620307500351), r14, 1.1399999856948853)
			r14 = fma(r22, (-0.090000003576278687), 0.090000003576278687)
			r27 = (r8 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(r22, (-1.1399999856948853), 1.1399999856948853)
			r29 = (r8 > 0.0)
			r8 = (r29 and 1.0 or 0.0)
			r29 = fma(r22, (-0.090000003576278687), 0.090000003576278687)
			r30 = fma(0.70588243543896112, r9, 1.0199999809265137)
			r31 = fma(0.70588243543896112, r9, 1.0199999809265137)
			r32 = fma((-1.4117648708779222), r9, 0.79000002145767212)
			r9 = (0.0 - r20)
			r20 = (r9 + r2)
			r2 = (0.0 - r25)
			r9 = fma(r22, r2, r22)
			r22 = (r4 + r7)
			r2 = (r4 + r13)
			r33 = (0.0 - r28)
			r28 = (r33 + r8)
			r33 = (r7 + r13)
			r8 = fma(r23, r9, r29)
			r29 = fma(r22, 0.5, (-0.5))
			r22 = fma(r2, 0.5, (-0.5))
			r2 = fma(r33, 0.5, (-0.5))
			r33 = (r3 + (-0.62999999523162842))
			r23 = fma(r26, r9, r27)
			r27 = (r29 * 0)
			r29 = (r22 * 0.087266460061073303)
			r22 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r35 = (r3 >= 0.28999999165534973)
			r36 = (r35 and 1.0 or 0.0)
			r35 = (r2 * 0)
			r2 = fma(r33, 0.2727275190274257, 1.1399999856948853)
			r37 = fma(r33, 0.2727275190274257, 1.1399999856948853)
			r38 = fma(r27, 2.0, 0)
			r27 = fma(r33, (-1.4545453006078588), 0.55000001192092896)
			r33 = (0.0 - r36)
			r39 = fma(r25, r33, r25)
			r25 = fma(r35, 2.0, 0)
			r35 = (r3 >= 0.46000000834465027)
			r33 = (r35 and 1.0 or 0.0)
			r35 = fma(r24, r9, r14)
			r9 = (r20 * 1)
			r20 = fma(r29, 2.0, 0.01745329238474369)
			r29 = fma(r11, r39, r8)
			r11 = fma(r12, r39, r23)
			r12 = (0.0 - r33)
			r23 = fma(r36, r12, r36)
			r12 = fma(r6, r39, r35)
			r6 = (r38 * r9)
			r39 = (r28 * 0)
			r28 = (r10 * 0)
			r10 = fma(r16, r23, r29)
			r16 = fma(r17, r23, r12)
			r12 = fma(r18, r23, r11)
			r11 = A.ScaleAttr[2]
			r23 = fma(r6, (-2.0), r38)
			r38 = (r25 * r39)
			r6 = (r20 * r28)
			r18 = (r28 * r34)
			r28 = (r3 >= 0.62999999523162842)
			r17 = (r28 and 1.0 or 0.0)
			r28 = (r39 * r26)
			r39 = (r9 * r22)
			r9 = fma(r38, (-2.0), r25)
			r38 = fma(r6, (-2.0), r20)
			r6 = fma(r18, (-2.0), r34)
			r18 = (0.0 - r17)
			r34 = fma(r33, r18, r33)
			r33 = (r3 >= 0.85000002384185791)
			r18 = (r33 and 1.0 or 0.0)
			r33 = fma(r28, (-2.0), r26)
			r28 = fma(r39, (-2.0), r22)
			r22 = (r13 + (-0.5))
			r13 = (r4 + (-0.5))
			r4 = (r7 + (-0.5))
			r7 = fma(r31, r34, r16)
			r31 = (0.0 - r18)
			r16 = fma(r17, r31, r17)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = fma(r22, 6.2831854820251465, r6)
			r22 = fma(r30, r34, r10)
			r30 = fma(r13, 0, r28)
			r28 = fma(r4, 0, r33)
			r33 = fma(r37, r16, r7)
			r7 = A.ScaleAttr[3]
			r37 = (0.0 - r3)
			r4 = fma(r18, r37, r18)
			r18 = fma(r32, r34, r12)
			r34 = fma(r2, r16, r22)
			r22 = fma(r19, r4, r33)
			r19 = fma(r9, r1, r28)
			r9 = fma(r27, r16, r18)
			r16 = fma(r5, r4, r34)
			r5 = fma(r23, r1, r30)
			r23 = fma(r3, 1.2000000476837158, r22)
			r22 = fma(r38, r1, r17)
			r17 = fma(r21, r4, r9)
			r9 = sin(r19)
			r4 = fma(r3, 1.2000000476837158, r16)
			r16 = cos(r19)
			r19 = (r23 * r11)
			r11 = cos(r5)
			r23 = fma(r3, 0, r17)
			r3 = sin(r5)
			r5 = (r15 * r4)
			r15 = cos(r22)
			r4 = sin(r22)
			K[10] = (r19 * D[3][3])
			r19 = (r23 * r7)
			K[13] = (r5 * D[3][2])
			r5 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r22 = (r11 * r16)
			r17 = (r3 * r16)
			r21 = (r3 * r9)
			K[21] = (r15 * r11)
			K[22] = (r15 * r16)
			K[19] = (r19 * D[3][4])
			K[24] = (r15 * r3)
			r3 = (r11 * r9)
			K[18] = (r15 * r9)
			K[29] = (0.0 - r4)
			K[7] = fma(r4, r22, r21)
			r15 = (0.0 - r3)
			K[27] = fma(r4, r17, r15)
			r15 = (0.0 - r17)
			K[8] = fma(r4, r3, r15)
			K[11] = fma(r4, r21, r22)
			r21 = (r5 * D[6][1])
			r22 = (r5 * D[5][1])
			r4 = (r5 * D[4][1])
			r5 = fma(r23, D[6][2], r21)
			r21 = fma(r23, D[5][2], r22)
			r22 = fma(r23, D[4][2], r4)
			r4 = fma(r7, D[4][3], r22)
			r22 = fma(r7, D[5][3], r21)
			K[16] = (r4 + D[4][4])
			r4 = fma(r7, D[6][3], r5)
			K[15] = (r22 + D[5][4])
			K[14] = (r4 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[10] * r5)
			r5 = (K[13] * r8)
			r8 = (r6 * K[29])
			r9 = (K[19] * r7)
			r7 = (r6 * K[21])
			r10 = (r6 * K[24])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[22], r8)
			r8 = fma(r5, K[7], r7)
			r7 = fma(K[18], r9, r6)
			r6 = fma(r5, K[27], r10)
			r10 = fma(0.0, r5, r11)
			r11 = fma(K[8], r9, r8)
			r8 = (0.0 + r7)
			r7 = fma(K[11], r9, r6)
			r6 = (0.0 + r11)
			r11 = (r8 * K[28])
			r5 = fma(0.0, r9, r10)
			r10 = fma(r6, K[23], r11)
			r11 = (r8 * K[30])
			r9 = (0.0 + r7)
			r7 = (r8 * K[25])
			r8 = (r5 + 1.0)
			r5 = fma(r6, K[9], r11)
			r11 = fma(r9, K[20], r10)
			r10 = fma(r6, K[26], r7)
			r7 = fma(r9, K[17], r5)
			r5 = fma(K[16], r8, r11)
			r11 = fma(r9, K[12], r10)
			r9 = fma(K[15], r8, r7)
			r7 = (r5 * W[11][1])
			r10 = (r5 * W[10][1])
			r6 = (r5 * W[9][1])
			r12 = (r5 * W[8][1])
			r5 = fma(K[14], r8, r11)
			r8 = fma(r9, W[11][2], r7)
			r7 = fma(r9, W[10][2], r10)
			r10 = fma(r9, W[9][2], r6)
			r6 = fma(r9, W[8][2], r12)
			r12 = fma(r5, W[11][3], r8)
			r8 = fma(r5, W[10][3], r7)
			r7 = fma(r5, W[9][3], r10)
			r10 = fma(r5, W[8][3], r6)
			r6 = (r12 + W[11][4])
			r12 = (r8 + W[10][4])
			r8 = (r7 + W[9][4])
			r7 = (r10 + W[8][4])
			r2 = r7
			r4 = r8
			r1 = r12
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

