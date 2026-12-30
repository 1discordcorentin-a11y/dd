-- oink.industries
-- lua source: lua/zarev/vp/za0223/ew0223_bullet__hit.lua
local H = ...
local abs = H.abs
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[3]
			r2 = A.RandomAttr[2]
			r7 = (r4 * 2.0)
			r8 = floor(r7)
			r7 = (r8 > 0.0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = (r5 * 2.0)
			r10 = (r8 < 0.0)
			r8 = (r10 and 1.0 or 0.0)
			r10 = floor(r7)
			r7 = (r2 * 2.0)
			r11 = (r3 + 0)
			r12 = floor(r7)
			r7 = fma(r11, (-1.5384615031925166), 0.80000001192092896)
			r13 = fma(r11, (-1.5384615031925166), 0.80000001192092896)
			r14 = fma(r11, (-1.5384615031925166), 0.80000001192092896)
			r11 = (r3 + (-0.50999999046325684))
			r15 = (r10 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r12 < 0.0)
			r17 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r8)
			r8 = (r15 + r9)
			r9 = fma(r11, (-0.30612245518582293), 0.15000000596046448)
			r15 = fma(r11, (-0.30612245518582293), 0.15000000596046448)
			r18 = fma(r11, (-0.30612245518582293), 0.15000000596046448)
			r11 = (r10 > 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r4 + r5)
			r19 = (r12 > 0.0)
			r12 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r16)
			r16 = (r19 + r10)
			r10 = (0.0 - r17)
			r17 = (r10 + r12)
			r12 = (r2 + r5)
			r10 = (r3 + (-0.12999999523162842))
			r19 = fma(r12, 0.5, (-0.5))
			r12 = (r3 >= 0)
			r20 = (r12 and 1.0 or 0.0)
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma((-1.1842105882319727), r10, 0.60000002384185791)
			r21 = fma((-1.1842105882319727), r10, 0.60000002384185791)
			r22 = fma((-1.1842105882319727), r10, 0.60000002384185791)
			r10 = (r4 + r2)
			r23 = (r19 * 0)
			r19 = (r3 >= 0.12999999523162842)
			r24 = (r19 and 1.0 or 0.0)
			r19 = fma(r20, (-0.80000001192092896), 0.80000001192092896)
			r25 = fma(r10, 0.5, (-0.5))
			r10 = fma(r23, 2.0, 0)
			r23 = fma(r20, (-0.80000001192092896), 0.80000001192092896)
			r26 = fma(r20, (-0.80000001192092896), 0.80000001192092896)
			r27 = (r12 * 0)
			r12 = (0.0 - r24)
			r28 = fma(r20, r12, r20)
			r20 = (r25 * 0)
			r25 = (r3 >= 0.50999999046325684)
			r12 = (r25 and 1.0 or 0.0)
			r25 = (r17 * 0)
			r17 = fma(r27, 2.0, 0)
			r27 = fma(r7, r28, r23)
			r23 = fma(r20, 2.0, 0)
			r20 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = fma(r14, r28, r26)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = fma(r13, r28, r19)
			r19 = (0.0 - r12)
			r28 = fma(r24, r19, r24)
			r24 = (r16 * 0)
			r16 = (0.0 - r3)
			r19 = fma(r12, r16, r12)
			r12 = (r8 * 0)
			r8 = fma(r21, r28, r26)
			r26 = A.ScaleAttr[4]
			r21 = fma(r11, r28, r27)
			r11 = fma(r22, r28, r30)
			r22 = A.LocalVecAttr[1]
			r30 = A.LocalVecAttr[2]
			r28 = A.LocalVecAttr[3]
			r27 = (r23 * r25)
			r16 = fma(r15, r19, r8)
			r15 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r14 = (r1 + D[2][4])
			r31 = fma(r9, r19, r21)
			r21 = fma(r27, (-2.0), r23)
			r27 = fma(r18, r19, r11)
			r19 = (r10 * r24)
			r18 = (r24 * r7)
			r24 = (r14 * r14)
			r11 = (r25 * r20)
			r25 = (r17 * r12)
			r23 = (r12 * r29)
			r12 = fma(r19, (-2.0), r10)
			r19 = fma(r18, (-2.0), r7)
			r18 = (r24 * 0)
			r24 = fma(r11, (-2.0), r20)
			r11 = fma(r25, (-2.0), r17)
			r17 = fma(r23, (-2.0), r29)
			r29 = (r18 * 0.5)
			r23 = (r29 * 0)
			r29 = (r18 * 0.5)
			r25 = (r29 * (-1))
			r29 = (r18 * 0.5)
			r18 = (r29 * 0)
			r29 = fma(r14, r22, r23)
			r23 = A.ScaleAttr[2]
			r22 = abs(W[16][1])
			r20 = (0.0 == r22)
			r22 = A.ScaleAttr[3]
			r7 = fma(r14, r30, r25)
			r30 = fma(r29, r26, r15)
			r29 = fma(r3, 0, r31)
			r31 = fma(r3, 0, r16)
			r16 = fma(r3, 0, r27)
			r3 = fma(r14, r28, r18)
			r14 = (r4 + (-0.5))
			r28 = (r2 + (-0.5))
			r18 = (r5 + (-0.5))
			r27 = (r30 * D[5][1])
			r15 = (r30 * D[6][1])
			r25 = fma(r7, r26, r8)
			r8 = (r30 * D[4][1])
			r30 = fma(r14, 6.2831854820251465, r24)
			r24 = fma(r28, 6.2831854820251465, r19)
			r19 = fma(r18, 6.2831854820251465, r17)
			r17 = fma(r3, r26, r13)
			r3 = abs(W[16][3])
			r26 = (0.0 == r3)
			r3 = (r26 and r20)
			r20 = fma(r25, D[5][2], r27)
			r27 = fma(r25, D[6][2], r15)
			r15 = fma(r25, D[4][2], r8)
			r25 = fma(r21, r1, r30)
			r30 = fma(r12, r1, r24)
			r12 = fma(r11, r1, r19)
			r11 = (r6 * r29)
			r29 = (r31 * r23)
			r23 = (r16 * r22)
			r16 = fma(r17, D[5][3], r20)
			r20 = fma(r17, D[6][3], r27)
			r27 = fma(r17, D[4][3], r15)
			K[16] = (r11 * D[3][2])
			K[12] = (r29 * D[3][3])
			K[13] = (r23 * D[3][4])
			K[29] = (r16 + D[5][4])
			K[11] = (r20 + D[6][4])
			K[9] = (r27 + D[4][4])
			if r3 then
				r3 = (0.0 > W[16][3])
				r27 = (0.0 > W[16][1])
				r20 = (not r3)
				r3 = (r20 and 0.0 or 3.1415927410125732)
				r20 = r3
				if r27 then
					r27 = (0.0 - r3)
					r3 = (r27 + (-0.0))
					r20 = r3
				end
				r3 = r20
			else
				r20 = abs(W[16][1])
				r27 = (i2f(2139095040) == r20)
				r20 = abs(W[16][3])
				r16 = (i2f(2139095040) == r20)
				r20 = (r16 and r27)
				if r20 then
					r20 = (0.0 > W[16][3])
					r16 = (0.0 > W[16][1])
					r27 = (not r20)
					r20 = (r27 and 0.785398185 or 2.356194496154785)
					r27 = r20
					if r16 then
						r16 = (0.0 - r20)
						r20 = (r16 + (-0.0))
						r27 = r20
					end
					r3 = r27
				else
					r27 = (0.0 > W[16][3])
					r20 = abs(W[16][1])
					r16 = abs(W[16][3])
					r23 = mx(r20, r16)
					r20 = abs(W[16][1])
					r16 = abs(W[16][3])
					r29 = mn(r20, r16)
					r20 = (r23 >= 16.0)
					r16 = r23
					r11 = r29
					if r20 then
						r17 = (r23 * 0.0625)
						r16 = r17
					end
					if r20 then
						r20 = (r29 * 0.0625)
						r11 = r20
					end
					r20 = (1.0 / r16)
					r16 = abs(W[16][1])
					r29 = abs(W[16][3])
					r17 = (r16 > r29)
					r16 = (r20 * r11)
					r11 = (r16 * r16)
					r20 = (r11 + 11.3353882)
					r29 = fma(r11, (-0.8233629465103149), (-5.67486715))
					r23 = fma(r11, r20, 28.84246826171875)
					r20 = fma(r11, r29, (-6.565555095672607))
					r29 = fma(r11, r23, 19.696670532226562)
					r23 = (r11 * r20)
					r20 = (1.0 / r29)
					r29 = (r16 * r23)
					r23 = fma(r29, r20, r16)
					r29 = r23
					if r17 then
						r17 = (0.0 - r23)
						r23 = (r17 + 1.57079637)
						r29 = r23
					end
					r23 = (0.0 > W[16][1])
					r17 = r29
					if r27 then
						r27 = (0.0 - r29)
						r29 = (r27 + 3.14159274)
						r17 = r29
					end
					r3 = r17
					if r23 then
						r23 = (0.0 - r17)
						r17 = (r23 + (-0.0))
						r3 = r17
					end
				end
			end
			r17 = (r30 + r3)
			r3 = cos(r12)
			r30 = cos(r25)
			r23 = sin(r25)
			r25 = sin(r17)
			r29 = cos(r17)
			r17 = (r23 * r25)
			K[18] = sin(r12)
			K[7] = (r23 * r3)
			r12 = (r29 * r30)
			K[10] = (r3 * r30)
			r27 = (r25 * r30)
			r30 = (r23 * r29)
			K[8] = (r3 * r25)
			K[14] = (r29 * r3)
			K[17] = fma(K[18], r12, r17)
			r3 = (0.0 - r27)
			K[19] = fma(K[18], r30, r3)
			K[28] = fma(K[18], r17, r12)
			r17 = (0.0 - r30)
			K[23] = fma(K[18], r27, r17)
			r27 = (r2 * 0)
			r17 = (r4 * 0)
			r30 = fma(r27, (-2.0), 0)
			r27 = fma(r5, 6.2831854820251465, 6.2831854820251465)
			r5 = fma(r17, (-2.0), 0)
			r17 = fma(r1, 0, r27)
			r27 = fma(r2, 0, 1.75)
			r12 = fma(r1, 0, r30)
			r30 = fma(r4, 0, 1.75)
			r3 = (r4 > 0.5)
			r4 = (r2 > 0.5)
			r2 = (not r3)
			r3 = (true or r2)
			K[27] = (((r3 and tobit(-1) or 0)) ~= 0)
			K[26] = fma(r1, 0, r27)
			r27 = (0.0 - r5)
			r5 = fma(r1, 0, r27)
			K[20] = fma(r1, 0, r30)
			r30 = (not r4)
			r4 = (true or r30)
			K[21] = (((r4 and tobit(-1) or 0)) ~= 0)
			r4 = (0.0 - r17)
			K[22] = sin(r4)
			K[25] = cos(r4)
			r4 = fma(1, 0, r12)
			K[15] = fma(1, 0, r5)
			K[24] = (0.0 - r4)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
		r5 = 0
		r6 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r5 = 0
			r4 = 0
			r3 = 1
			r6 = 0
		else
			r7 = px
			r8 = py
			r9 = pz
			r10 = nx
			r11 = ny
			r12 = nz
			r13 = fma(0.5, 0, r7)
			r7 = fma(0.5, 0, r8)
			r8 = (K[13] * r9)
			r9 = (K[16] * r13)
			r13 = (K[12] * r7)
			r7 = (0.0 - r13)
			r14 = (K[18] * r7)
			r7 = (K[10] * r11)
			r15 = (r13 * K[10])
			r16 = (r13 * K[7])
			r13 = (K[7] * r11)
			r17 = (0.0 - r11)
			r11 = (K[18] * r17)
			r17 = fma(r9, K[14], r14)
			r14 = fma(K[14], r10, r11)
			r11 = fma(K[17], r9, r15)
			r15 = fma(K[17], r10, r7)
			r7 = fma(K[8], r8, r17)
			r17 = fma(K[19], r10, r13)
			r10 = fma(K[8], r12, r14)
			r14 = fma(r9, K[19], r16)
			r9 = fma(K[23], r8, r11)
			r11 = (K[9] + r7)
			r7 = fma(K[23], r12, r15)
			r15 = fma(K[28], r12, r17)
			r12 = (r10 * W[2][1])
			r17 = (r10 * W[1][1])
			r16 = (r10 * W[0][1])
			r10 = fma(K[28], r8, r14)
			r8 = (K[29] + r9)
			r9 = (r11 * W[0][1])
			r14 = fma(r7, W[2][2], r12)
			r12 = fma(r7, W[1][2], r17)
			r17 = fma(r7, W[0][2], r16)
			r16 = (K[11] + r10)
			r10 = (r11 * W[1][1])
			r7 = fma(r8, W[0][2], r9)
			r9 = fma(r15, W[2][3], r14)
			r14 = fma(r15, W[1][3], r12)
			r12 = fma(r15, W[0][3], r17)
			r15 = (r11 * W[2][1])
			r17 = fma(r8, W[1][2], r10)
			r10 = fma(r16, W[0][3], r7)
			r7 = fma(0.0, W[1][4], r14)
			r14 = fma(0.0, W[0][4], r12)
			r12 = fma(r8, W[2][2], r15)
			r15 = fma(r16, W[1][3], r17)
			r17 = (r10 + W[0][4])
			r10 = (r14 * r14)
			r13 = fma(r16, W[2][3], r12)
			r12 = (r15 + W[1][4])
			r15 = (r17 * r17)
			r18 = fma(0.0, W[2][4], r9)
			r9 = fma(r7, r7, r10)
			r10 = (r13 + W[2][4])
			r13 = fma(r12, r12, r15)
			r15 = fma(r18, r18, r9)
			r9 = rsq(r15)
			r15 = fma(r10, r10, r13)
			r13 = rsq(r15)
			r15 = (r18 * r9)
			r18 = (r14 * r9)
			r14 = (r17 * r13)
			r19 = (r7 * r9)
			r7 = (r10 * r13)
			r9 = mx(r15, 0.20000000298023224)
			r15 = (r12 * r13)
			r13 = (r18 * r14)
			r20 = (r9 + (-0.0))
			r9 = clamp(r20, 0.0, 1.0)
			r20 = fma(r19, r15, r13)
			r13 = fma(r7, r9, r20)
			r20 = (r18 * r13)
			r18 = (r19 * r13)
			r19 = (r9 * r13)
			r9 = fma(r20, (-2.0), r14)
			r14 = fma(r18, (-2.0), r15)
			r15 = fma(r19, (-2.0), r7)
			r19 = (0.0 + r9)
			r7 = (0.0 + r14)
			r18 = (r15 + 1.0)
			r15 = (r19 * r19)
			r19 = fma(r7, r7, r15)
			r15 = fma(r18, r18, r19)
			r18 = sqrt(r15)
			r15 = (r11 * W[8][1])
			r19 = (r18 * 2.0)
			r18 = (1.0 / r19)
			r19 = (r17 * W[7][1])
			r7 = (r17 * W[6][1])
			r17 = fma(r9, r18, 0.5)
			r9 = (0.0 - r18)
			r18 = fma(r14, r9, 0.5)
			r14 = fma(r12, W[7][2], r19)
			r19 = fma(r12, W[6][2], r7)
			r7 = (r10 + 0.05000000074505806)
			r10 = (r11 * W[3][1])
			r12 = r18
			r9 = r17
			if (not K[21]) then
				r20 = (0.0 - r18)
				r18 = (r20 + 1.0)
				r12 = r18
			end
			r18 = fma(r8, W[3][2], r10)
			r10 = fma(r7, W[7][3], r14)
			r14 = fma(r7, W[6][3], r19)
			r19 = fma(r16, W[3][3], r18)
			r18 = (r19 + W[3][4])
			if (not K[27]) then
				r19 = (0.0 - r17)
				r17 = (r19 + 1.0)
				r9 = r17
			end
			r17 = fma(1, r12, (-0.5))
			r12 = (r11 * W[11][1])
			r19 = fma(r18, W[7][4], r10)
			r10 = (r11 * W[9][1])
			r11 = (1.0 / r19)
			r19 = fma(1, r9, (-0.5))
			r9 = (K[25] * r17)
			r7 = fma(r8, W[11][2], r12)
			r12 = (r17 * K[22])
			r17 = fma(r8, W[9][2], r10)
			r10 = fma(r19, K[22], r9)
			r9 = fma(r18, W[6][4], r14)
			r14 = fma(r8, W[8][2], r15)
			r15 = fma(r16, W[11][3], r7)
			r7 = (0.0 - r12)
			r12 = fma(K[25], r19, r7)
			r19 = fma(r10, K[26], K[24])
			r10 = fma(r16, W[9][3], r17)
			r17 = (r9 * r11)
			r11 = fma(r16, W[8][3], r14)
			r16 = (r15 + W[11][4])
			r15 = fma(r12, K[20], K[15])
			r12 = (r10 + W[9][4])
			r10 = (r11 + W[8][4])
			r11 = (r17 * r16)
			r17 = (r15 + 0.5)
			r4 = r10
			r6 = r12
			r1 = r11
			r3 = r16
			r16 = (r19 + 0.5)
			r2 = r17
			r5 = r16
		end
	end
	return r4, r6, r1, r3, r2, r5
end
return {pre = pre, vert = vert}

