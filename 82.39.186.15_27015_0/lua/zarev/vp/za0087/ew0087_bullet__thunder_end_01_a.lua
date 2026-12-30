-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_bullet__thunder_end_01_a.lua
local H = ...
local abs = H.abs
local bnot = H.bnot
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r5 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = A.EmtMat2Attr[4]
			r12 = (r3 + (-0.5899999737739563))
			r13 = A.EmtMat1Attr[1]
			r14 = A.EmtMat1Attr[2]
			r15 = A.EmtMat1Attr[3]
			r16 = A.EmtMat1Attr[4]
			r17 = A.EmtMat0Attr[1]
			r18 = A.EmtMat0Attr[2]
			r19 = A.EmtMat0Attr[3]
			r20 = A.EmtMat0Attr[4]
			r21 = A.RandomAttr[2]
			r22 = (r5 * r8)
			r8 = A.RandomAttr[3]
			r23 = (r5 * r13)
			r13 = fma(r2, r9, r22)
			r22 = (r5 * r17)
			r17 = fma(r2, r14, r23)
			r23 = (r4 + r21)
			r14 = fma(r7, r10, r13)
			r13 = fma(r2, r18, r22)
			r2 = fma(r7, r15, r17)
			r17 = fma(r23, 0.5, (-0.5))
			r23 = fma(r7, r19, r13)
			r7 = (r21 + r8)
			r19 = (r4 + r8)
			r13 = fma(r7, 0.5, (-0.5))
			r7 = fma(r19, 0.5, (-0.5))
			K[17] = (r2 + r16)
			K[10] = (r23 + r20)
			r23 = (r4 * 2.0)
			r20 = floor(r23)
			K[9] = (r14 + r11)
			r11 = (r20 < 0.0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = (r20 > 0.0)
			r20 = (r11 and 1.0 or 0.0)
			r11 = (r21 * 2.0)
			r23 = floor(r11)
			r11 = (r3 + 0)
			r16 = (0.0 - r14)
			r14 = (r16 + r20)
			r16 = (r8 * 2.0)
			r20 = fma(0, r11, 2.9800000190734863)
			r2 = floor(r16)
			r16 = fma(0, r11, 2.9800000190734863)
			r19 = fma(0, r11, 2.9800000190734863)
			r11 = (r23 < 0.0)
			r15 = (r11 and 1.0 or 0.0)
			r11 = (r23 > 0.0)
			r23 = (r11 and 1.0 or 0.0)
			r11 = fma(2.7317068632127279, r12, 3.5)
			r18 = (r3 >= 0)
			r22 = (r18 and 1.0 or 0.0)
			r18 = fma(0, r12, 2.9800000190734863)
			r10 = (r3 >= 0.20999999344348907)
			r5 = (r10 and 1.0 or 0.0)
			r10 = fma(2.7317068632127279, r12, 3.5)
			r12 = (0.0 - r15)
			r15 = (r12 + r23)
			r23 = (r2 < 0.0)
			r12 = (r23 and 1.0 or 0.0)
			r23 = (r2 > 0.0)
			r2 = (r23 and 1.0 or 0.0)
			r23 = fma(r22, (-2.9800000190734863), 2.9800000190734863)
			r9 = (0.0 - r22)
			r24 = fma(r5, r9, r22)
			r9 = (r3 + (-0.20999999344348907))
			r25 = fma(r22, (-2.9800000190734863), 2.9800000190734863)
			r26 = (r13 * 0)
			r13 = fma(r20, r24, r23)
			r23 = fma(r9, 1.3684210732703073, 2.9800000190734863)
			r20 = fma(r9, 0, 2.9800000190734863)
			r27 = fma(r9, 1.3684210732703073, 2.9800000190734863)
			r9 = fma(r22, (-2.9800000190734863), 2.9800000190734863)
			r22 = (r7 * 0)
			r7 = (r17 * 0)
			r17 = fma(r16, r24, r25)
			r16 = (0.0 - K[10])
			r25 = (r16 + W[17][1])
			r16 = fma(r26, 2.0, 0)
			r26 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = (0.0 - r12)
			r12 = (r30 + r2)
			r2 = fma(r19, r24, r9)
			r19 = fma(r7, 2.0, 0)
			r7 = abs(r25)
			r9 = (r7 == 0.0)
			r7 = (0.0 - K[9])
			r24 = (r7 + W[17][3])
			r7 = fma(r22, 2.0, 0)
			r22 = (r15 * 0)
			r15 = (r3 >= 0.5899999737739563)
			r30 = (r15 and 1.0 or 0.0)
			r15 = (r14 * 1)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = (r12 * 0)
			r12 = abs(r24)
			r31 = (r12 == 0.0)
			r12 = (((r31 and tobit(-1) or 0)) == 0)
			r32 = (((r31 and tobit(-1) or 0)) < 0)
			r31 = abs(r24)
			r33 = (r31 == 0.0)
			r31 = (r33 and r9)
			r33 = (0.0 - r30)
			r34 = fma(r5, r33, r5)
			r33 = f2i(r34)
			r5 = ((r31 and tobit(-1) or 0))
			r35 = fma(r23, r34, r13)
			r13 = fma(r20, r34, r17)
			r17 = (0.0 - r3)
			r20 = fma(r30, r17, r30)
			r30 = fma(r27, r34, r2)
			r27 = (r19 * r22)
			r2 = (r16 * r14)
			r34 = (0.0 - W[17][1])
			r17 = (K[10] + r34)
			r34 = (r14 * r28)
			if r31 then
				r14 = (0.0 - K[9])
				r23 = (0.0 - W[17][3])
				r36 = (r14 < r23)
				r14 = ((r36 and tobit(-1) or 0))
			else
				r14 = (-1)
			end
			r36 = fma(r11, r20, r35)
			r11 = fma(r27, (-2.0), r19)
			r19 = fma(r2, (-2.0), r16)
			r2 = (r7 * r15)
			r16 = (0.0 - W[17][2])
			r27 = (K[17] + r16)
			r16 = (r15 * r29)
			r15 = A.ScaleAttr[2]
			r35 = (r17 * r17)
			r17 = fma(r34, (-2.0), r28)
			r34 = A.ScaleAttr[3]
			r28 = fma(r10, r20, r30)
			r30 = (r22 * r26)
			r22 = fma(r27, r27, r35)
			r35 = (0.0 - K[10])
			r10 = (0.0 - W[17][1])
			r23 = (r35 > r10)
			r10 = (r23 and r31)
			r23 = fma(r18, r20, r13)
			r18 = r27
			if r31 then
				r27 = bnot(r14)
				r14 = (((r27 ~= 0)) and 0.0 or 3.1415927410125732)
				r18 = r14
			end
			r14 = fma(r2, (-2.0), r7)
			r7 = fma(r30, (-2.0), r26)
			r30 = fma(r16, (-2.0), r29)
			r16 = (r8 + (-0.5))
			r8 = (r4 + (-0.5))
			r4 = (r21 + (-0.5))
			r21 = f2i(r18)
			r29 = f2i(r4)
			r26 = r16
			if r31 then
				r2 = (0.0 - r18)
				r18 = (r2 + (-0.0))
				r33 = f2i(r18)
			end
			r18 = fma(r3, 4.619999885559082, r36)
			r36 = fma(r3, 2.9800000190734863, r23)
			r23 = fma(r3, 4.619999885559082, r28)
			r3 = (0.0 - W[17][3])
			r28 = (K[9] + r3)
			r3 = fma(r16, 0, r30)
			r30 = fma(r8, 0, r7)
			r7 = fma(r4, 0, r17)
			if r10 then
				r21 = r33
			end
			r33 = (r6 * r18)
			r18 = fma(r28, r28, r22)
			r28 = fma(r14, r1, r3)
			r14 = fma(r11, r1, r30)
			r30 = fma(r19, r1, r7)
			r7 = (r36 * r15)
			r36 = (r23 * r34)
			if r31 then
				r29 = r21
			end
			r21 = (not r12)
			r12 = (r32 or r21)
			r32 = (r9 and r12)
			r12 = r29
			r9 = i2f(r29)
			if (not r32) then
				r32 = abs(r25)
				r29 = (r32 == i2f(2139095040))
				r32 = abs(r24)
				r21 = (r32 == i2f(2139095040))
				r32 = (((r21 and tobit(-1) or 0)) == 0)
				r31 = (((r21 and tobit(-1) or 0)) < 0)
				r21 = abs(r24)
				r34 = (r21 == i2f(2139095040))
				r21 = (r34 and r29)
				if r21 then
					r34 = (0.0 - K[9])
					r23 = (0.0 - W[17][3])
					r15 = (r34 < r23)
					r5 = ((r15 and tobit(-1) or 0))
				end
				if r21 then
					r12 = 1061752795
				end
				r15 = (0.0 - K[10])
				r34 = (0.0 - W[17][1])
				r23 = (r15 > r34)
				r15 = (r23 and r21)
				r23 = i2f(r12)
				if r21 then
					r34 = bnot(r5)
					r5 = (((r34 ~= 0)) and i2f(r12) or 2.356194496154785)
					r23 = r5
				end
				r5 = r23
				if r21 then
					r21 = (0.0 - r23)
					r23 = (r21 + (-0.0))
					r26 = r23
				end
				if r15 then
					r5 = r26
				end
				r26 = (not r32)
				r32 = (r31 or r26)
				r31 = (r29 and r32)
				r9 = r5
				if (not r31) then
					r31 = abs(r25)
					r5 = abs(r24)
					r32 = mx(r31, r5)
					r31 = abs(r25)
					r5 = abs(r24)
					r29 = mn(r31, r5)
					r31 = (0.0 - K[9])
					r5 = (0.0 - W[17][3])
					r26 = (r31 < r5)
					r31 = (r32 >= 16.0)
					r5 = r32
					r15 = r29
					if r31 then
						r23 = (r32 * 0.0625)
						r5 = r23
					end
					if r31 then
						r31 = (r29 * 0.0625)
						r15 = r31
					end
					r31 = (1.0 / r5)
					r5 = abs(r25)
					r25 = abs(r24)
					r24 = (r5 > r25)
					r25 = (r31 * r15)
					r15 = (r25 * r25)
					r31 = (r15 + 11.3353882)
					r5 = fma(r15, (-0.8233629465103149), (-5.67486715))
					r29 = fma(r15, r31, 28.84246826171875)
					r31 = fma(r15, r5, (-6.565555095672607))
					r5 = fma(r15, r29, 19.696670532226562)
					r29 = (r15 * r31)
					r15 = (1.0 / r5)
					r5 = (r25 * r29)
					r29 = fma(r5, r15, r25)
					r25 = r29
					if r24 then
						r24 = (0.0 - r29)
						r29 = (r24 + 1.57079637)
						r25 = r29
					end
					r29 = (0.0 - K[10])
					r24 = (0.0 - W[17][1])
					r15 = (r29 > r24)
					r29 = r25
					if r26 then
						r26 = (0.0 - r25)
						r25 = (r26 + 3.14159274)
						r29 = r25
					end
					r9 = r29
					if r15 then
						r15 = (0.0 - r29)
						r29 = (r15 + (-0.0))
						r9 = r29
					end
				end
			end
			r29 = (0.0 - r9)
			r9 = (r30 + r29)
			r30 = sqrt(r18)
			K[22] = (r7 * D[3][3])
			r7 = cos(r14)
			K[13] = (r36 * D[3][4])
			r36 = sin(r14)
			K[15] = (r33 * D[3][2])
			r33 = cos(r28)
			r14 = sin(r28)
			r28 = cos(r9)
			r18 = sin(r9)
			r9 = mn(r30, 5)
			K[18] = (r7 * r33)
			K[20] = (0.0 - r14)
			K[12] = (r36 * r33)
			r30 = (r7 * r28)
			r29 = (r36 * r28)
			r15 = (r36 * r18)
			K[16] = (r33 * r28)
			r28 = (r7 * r18)
			K[14] = (r33 * r18)
			K[19] = fma(r14, r30, r15)
			r33 = (0.0 - r28)
			K[8] = fma(r14, r29, r33)
			K[7] = (r9 * 0.20000000000000001)
			r9 = (0.0 - r29)
			K[21] = fma(r14, r28, r9)
			K[11] = fma(r14, r15, r30)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[22] * r5)
			r5 = (K[13] * r7)
			r7 = (K[15] * r8)
			r8 = (r6 * K[20])
			r9 = (r6 * K[18])
			r10 = (r6 * K[12])
			r6 = fma(r7, K[16], r8)
			r8 = fma(r7, K[19], r9)
			r9 = fma(K[14], r5, r6)
			r6 = fma(r7, K[8], r10)
			r10 = fma(K[21], r5, r8)
			r8 = fma(K[7], r9, K[10])
			r9 = fma(K[11], r5, r6)
			r5 = fma(K[7], r10, K[17])
			r10 = (r8 * W[11][1])
			r6 = (r8 * W[10][1])
			r7 = (r8 * W[9][1])
			r11 = (r8 * W[8][1])
			r8 = fma(K[7], r9, K[9])
			r9 = fma(r5, W[11][2], r10)
			r10 = fma(r5, W[10][2], r6)
			r6 = fma(r5, W[9][2], r7)
			r7 = fma(r5, W[8][2], r11)
			r11 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[10][3], r10)
			r10 = fma(r8, W[9][3], r6)
			r6 = fma(r8, W[8][3], r7)
			r7 = (r11 + W[11][4])
			r11 = (r9 + W[10][4])
			r9 = (r10 + W[9][4])
			r10 = (r6 + W[8][4])
			r2 = r10
			r4 = r9
			r1 = r11
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

