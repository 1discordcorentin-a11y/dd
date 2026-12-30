-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_impact__ring_omote.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[30] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[11] = r2
			if r9 then
				r6 = rsq(r10)
				r5 = r6
			end
			r6 = r5
			if r11 then
				r5 = (r13 * D[8][1])
				K[27] = r5
			else
				K[27] = 0
			end
			if r11 then
				r5 = (r13 * D[9][1])
				K[15] = r5
			else
				K[15] = 0
			end
			if r12 then
				r5 = (r2 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[29] = r10
			if r12 then
				r10 = (r2 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r8 + r7)
			K[18] = r5
			if r11 then
				r11 = (r13 * D[10][1])
				K[30] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[11] = r11
			end
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[29] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[19] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[24] = r12
			else
				K[24] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[20] = r12
			else
				K[20] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[19] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 * 2.0)
			r11 = (r9 * 2.0)
			r2 = floor(r12)
			r12 = floor(r11)
			r11 = (r3 + 0)
			r13 = (r2 < 0.0)
			r5 = (r13 and 1.0 or 0.0)
			r13 = fma(r11, 10.944444168497027, 1)
			r7 = fma(r11, 7.1666661699613137, 0)
			r8 = (r2 > 0.0)
			r2 = (r8 and 1.0 or 0.0)
			r8 = fma(r11, 10.944444168497027, 1)
			r11 = (r3 + (-0.40000000596046448))
			r14 = (r3 + (-0.18000000715255737))
			r15 = (0.0 - r5)
			r5 = (r15 + r2)
			r2 = (r6 * 2.0)
			r15 = fma(1.283332916928658, r11, 3.6400001049041748)
			r16 = floor(r2)
			r2 = (r12 < 0.0)
			r17 = (r2 and 1.0 or 0.0)
			r2 = fma(r14, 3.0454549087473204, 2.9700000286102295)
			r18 = fma(r14, 3.4090909275634229, 1.2899999618530273)
			r19 = fma((-0.49999992549419331), r11, 2.0399999618530273)
			r20 = (r12 > 0.0)
			r12 = (r20 and 1.0 or 0.0)
			r20 = fma(r14, 3.0454549087473204, 2.9700000286102295)
			r14 = fma(1.283332916928658, r11, 3.6400001049041748)
			r11 = (r3 >= 0)
			r21 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.18000000715255737)
			r22 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r17)
			r17 = (r11 + r12)
			r11 = (r16 < 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = fma(r21, (-1), 1)
			r23 = fma(r21, 0, 0)
			r24 = (0.0 - r22)
			r25 = fma(r21, r24, r21)
			r24 = fma(r21, (-1), 1)
			r21 = (r4 + r9)
			r26 = (r16 > 0.0)
			r16 = (r26 and 1.0 or 0.0)
			r26 = fma(r13, r25, r11)
			r11 = (r4 + r6)
			r13 = (r9 + r6)
			r27 = fma(r21, 0.5, (-0.5))
			r21 = (0.0 - r12)
			r12 = (r21 + r16)
			r16 = fma(r8, r25, r24)
			r24 = (r3 >= 0.40000000596046448)
			r8 = (r24 and 1.0 or 0.0)
			r24 = fma(r11, 0.5, (-0.5))
			r11 = (r3 >= 1)
			r3 = (r11 and 1.0 or 0.0)
			r11 = fma(r13, 0.5, (-0.5))
			r13 = (r27 * 0)
			r27 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r29 = fma(r7, r25, r23)
			r25 = A.ScaleAttr[3]
			r7 = (0.0 - r8)
			r23 = fma(r22, r7, r22)
			r22 = (r24 * 0)
			r24 = fma(r13, 2.0, 0)
			r13 = (r17 * 0)
			r17 = (r11 * 0)
			r11 = (r12 * 0)
			r12 = (r5 * 0)
			r5 = fma(r20, r23, r16)
			r16 = A.ScaleAttr[2]
			r20 = (0.0 - r3)
			r7 = fma(r8, r20, r8)
			r20 = fma(r18, r23, r29)
			r29 = (r24 * r13)
			r18 = fma(r17, 2.0, 0)
			r17 = fma(r2, r23, r26)
			r23 = fma(r22, 2.0, 0)
			r22 = (r13 * r27)
			r13 = (r11 * r21)
			r26 = (r12 * r28)
			r2 = fma(r19, r7, r20)
			r19 = fma(r15, r7, r17)
			r17 = fma(r14, r7, r5)
			r14 = fma(r22, (-2.0), r27)
			r22 = fma(r29, (-2.0), r24)
			r29 = fma(r13, (-2.0), r21)
			r21 = fma(r26, (-2.0), r28)
			r28 = (r18 * r11)
			r11 = (r23 * r12)
			r12 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = (r9 + (-0.5))
			r9 = fma(r28, (-2.0), r18)
			r18 = fma(r11, (-2.0), r23)
			r23 = fma(r12, 0, r14)
			r14 = fma(r4, 0, r21)
			r4 = fma(r6, 0, r29)
			r29 = fma(r3, 4.4099998474121094, r19)
			r19 = fma(r3, 1.7400000095367432, r2)
			r2 = A.ScaleAttr[4]
			r6 = (r1 + D[2][4])
			r21 = fma(r22, r1, r23)
			r22 = fma(r18, r1, r14)
			r14 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r12 = fma(r9, r1, r4)
			r4 = fma(r3, 4.4099998474121094, r17)
			r3 = (r10 * r29)
			r29 = (r19 * r16)
			r19 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r17 = cos(r22)
			K[16] = (r29 * D[3][3])
			r29 = cos(r21)
			r9 = sin(r21)
			r21 = sin(r22)
			r22 = cos(r12)
			r1 = (r4 * r25)
			r4 = sin(r12)
			K[22] = (r3 * D[3][2])
			r3 = ((-0.074000599547213899) * r6)
			r12 = exp2(r3)
			r3 = fma((-19.495720694526682), r12, 19.495720694526682)
			r12 = (0.0 - r3)
			r3 = (r12 + r6)
			r12 = (r3 * 19.999995231629555)
			r3 = (r12 * 0)
			r12 = (r3 * 0)
			r25 = (r3 * (-1))
			r11 = (r3 * 0)
			r3 = ((-0.074000599547213899) * r6)
			r6 = exp2(r3)
			r3 = fma(r6, (-19.999995231629555), 19.999995231629555)
			r6 = fma(r3, r14, r12)
			K[12] = (0.0 - r21)
			K[8] = (r17 * r22)
			K[9] = (r1 * D[3][4])
			K[10] = (r17 * r29)
			r1 = (r29 * r22)
			r12 = (r9 * r4)
			r14 = fma(r3, r18, r25)
			r25 = (r29 * r4)
			r29 = (r9 * r22)
			K[13] = fma(r21, r1, r12)
			K[21] = (r17 * r4)
			K[25] = (r17 * r9)
			r9 = fma(r3, r23, r11)
			r3 = (0.0 - r29)
			K[17] = fma(r21, r25, r3)
			r3 = fma(r14, r2, r16)
			r14 = fma(r6, r2, r19)
			r19 = (0.0 - r25)
			K[7] = fma(r21, r29, r19)
			r19 = fma(r9, r2, r10)
			K[26] = fma(r21, r12, r1)
			r12 = (r14 * D[4][1])
			r21 = (r14 * D[6][1])
			r1 = (r14 * D[5][1])
			r14 = fma(r3, D[4][2], r12)
			r12 = fma(r3, D[5][2], r1)
			r1 = fma(r19, D[4][3], r14)
			r14 = fma(r19, D[5][3], r12)
			r12 = fma(r3, D[6][2], r21)
			K[23] = (r1 + D[4][4])
			K[28] = (r14 + D[5][4])
			r14 = fma(r19, D[6][3], r12)
			K[14] = (r14 + D[6][4])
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r8)
			r8 = (K[22] * r6)
			r6 = (r5 * K[12])
			r9 = fma(r8, K[8], r6)
			r6 = (K[9] * r7)
			r7 = (r5 * K[10])
			r10 = fma(r8, K[13], r7)
			r7 = fma(K[21], r6, r9)
			r9 = (r5 * K[25])
			r11 = fma(K[17], r6, r10)
			r10 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[7], r9)
			r9 = (0.0 + r11)
			r11 = (r10 * K[27])
			r12 = fma(0.0, r8, r7)
			r8 = fma(K[26], r6, r5)
			r5 = (r10 * K[15])
			r7 = fma(r9, K[29], r11)
			r11 = fma(0.0, r6, r12)
			r6 = (0.0 + r8)
			r8 = (r10 * K[30])
			r10 = fma(r9, K[18], r5)
			r5 = fma(r6, K[24], r7)
			r7 = (r11 + 1.0)
			r11 = fma(r9, K[11], r8)
			r9 = fma(r6, K[20], r10)
			r10 = fma(K[23], r7, r5)
			r5 = fma(r6, K[19], r11)
			r6 = fma(K[28], r7, r9)
			r9 = (r10 * W[0][1])
			r11 = (r10 * W[1][1])
			r8 = (r10 * W[2][1])
			r12 = fma(K[14], r7, r5)
			r5 = (r10 * W[8][1])
			r7 = fma(r6, W[0][2], r9)
			r9 = fma(r6, W[1][2], r11)
			r11 = fma(r6, W[2][2], r8)
			r8 = (r10 * W[3][1])
			r13 = fma(r6, W[8][2], r5)
			r5 = fma(r12, W[0][3], r7)
			r7 = fma(r12, W[1][3], r9)
			r9 = fma(r12, W[2][3], r11)
			r11 = fma(r6, W[3][2], r8)
			r8 = (r10 * W[11][1])
			r14 = fma(r12, W[8][3], r13)
			r13 = (r5 + W[0][4])
			r5 = (r7 + W[1][4])
			r7 = (r9 + W[2][4])
			r9 = fma(r12, W[3][3], r11)
			r11 = (r14 + W[8][4])
			r14 = (r13 * W[7][1])
			r4 = r11
			r11 = (r7 + 0.20000000298023224)
			r7 = (r13 * W[6][1])
			r13 = (r9 + W[3][4])
			r9 = fma(r5, W[7][2], r14)
			r14 = fma(r5, W[6][2], r7)
			r5 = (r10 * W[9][1])
			r10 = fma(r11, W[7][3], r9)
			r9 = fma(r11, W[6][3], r14)
			r11 = fma(r6, W[11][2], r8)
			r8 = fma(r6, W[9][2], r5)
			r6 = fma(r13, W[7][4], r10)
			r10 = (1.0 / r6)
			r6 = fma(r13, W[6][4], r9)
			r13 = fma(r12, W[11][3], r11)
			r11 = fma(r12, W[9][3], r8)
			r8 = (r13 + W[11][4])
			r13 = (r11 + W[9][4])
			r2 = r8
			r11 = (r6 * r10)
			r3 = r13
			r13 = (r11 * r8)
			r1 = r13
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

